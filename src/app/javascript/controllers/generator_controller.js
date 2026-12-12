import { Controller } from "@hotwired/stimulus"

// XHR request generator (/test_server/generator/xhr).
//
// Sends `count` parallel requests to `url`, each aborted after `timeout` ms,
// and appends one result row per request. With "repeat" checked a new batch
// starts 2 seconds after the previous one finished, until "stop" is pressed.
//
// Like the former jQuery implementation (`cache: false`) every request gets a
// `_=<timestamp>` query parameter and an `X-Requested-With: XMLHttpRequest`
// header, so proxies see the same traffic as before.
export default class extends Controller {
  static targets = ["form", "url", "count", "timeout", "repeat", "spinner", "results", "header"]
  static values = { repeatDelay: { type: Number, default: 2000 } }

  connect() {
    this.running = false
  }

  disconnect() {
    this.stop()
  }

  async start(event) {
    event?.preventDefault()
    if (this.running) return

    this.running = true
    this.toggleSpinner(true)
    try {
      do {
        await this.runBatch()
        if (this.shouldRepeat()) await this.sleep(this.repeatDelayValue)
      } while (this.shouldRepeat())
    } finally {
      this.running = false
      this.toggleSpinner(false)
    }
  }

  stop(event) {
    event?.preventDefault()
    if (this.hasRepeatTarget) this.repeatTarget.checked = false
    this.stopped = true
    clearTimeout(this.repeatTimer)
    this.wakeUp?.()
  }

  reset(event) {
    event?.preventDefault()
    this.stop()
    HTMLFormElement.prototype.reset.call(this.formTarget)
    this.resultsTarget.querySelectorAll(".ts-result-row").forEach((row) => row.remove())
    this.resultsTarget.hidden = true
  }

  // Opens the generator with the current values in a new window/tab.
  clone(event) {
    event?.preventDefault()
    const params = new URLSearchParams(new FormData(this.formTarget))
    window.open(`${window.location.pathname}?${params}`, "_blank")
  }

  // private

  shouldRepeat() {
    return !this.stopped && this.hasRepeatTarget && this.repeatTarget.checked
  }

  async runBatch() {
    this.stopped = false
    const url = this.urlTarget.value
    const timeout = parseInt(this.timeoutTarget.value, 10) || 1000
    const count = Math.max(parseInt(this.countTarget.value, 10) || 1, 1)

    await Promise.all(Array.from({ length: count }, () => this.send(url, timeout)))
  }

  async send(url, timeout) {
    const started = performance.now()
    const controller = new AbortController()
    const timer = setTimeout(() => controller.abort(), timeout)
    let status = "fail"

    try {
      const response = await fetch(this.cacheBusted(url), {
        signal: controller.signal,
        cache: "no-store",
        headers: { "X-Requested-With": "XMLHttpRequest" }
      })
      await response.arrayBuffer()
      if (response.ok) status = "ok"
    } catch (_error) {
      status = "fail"
    } finally {
      clearTimeout(timer)
    }

    this.addResult(url, timeout, Math.round(performance.now() - started), status)
  }

  cacheBusted(url) {
    const target = new URL(url, window.location.href)
    target.searchParams.set("_", Date.now().toString())
    return target.toString()
  }

  addResult(url, timeout, runtime, status) {
    const row = document.createElement("tr")
    row.classList.add("ts-result-row", status === "ok" ? "ts-result-successfull-request" : "ts-result-failed-request")
    for (const value of [url, timeout, runtime, status]) {
      const cell = document.createElement("td")
      cell.textContent = value
      row.appendChild(cell)
    }
    this.headerTarget.after(row)
    this.resultsTarget.hidden = false
  }

  toggleSpinner(visible) {
    if (this.hasSpinnerTarget) this.spinnerTarget.classList.toggle("is-active", visible)
  }

  sleep(ms) {
    return new Promise((resolve) => {
      this.wakeUp = resolve
      this.repeatTimer = setTimeout(resolve, ms)
    })
  }
}
