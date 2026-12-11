require "rails_helper"

RSpec.describe TestServer::CommandRunner do
  subject(:runner) { described_class.new(timeout: 2) }

  it "captures exit status, stdout and stderr" do
    result = runner.run(["sh", "-c", "echo out; echo err >&2; exit 3"])

    expect(result.status).to eq 3
    expect(result.stdout).to eq ["out\n"]
    expect(result.stderr).to eq ["err\n"]
    expect(result).not_to be_success
  end

  it "does not dead-lock on output larger than a pipe buffer" do
    result = runner.run(["sh", "-c", "head -c 200000 /dev/zero | tr '\\0' 'a'"])

    expect(result.stdout.join.bytesize).to eq 200_000
    expect(result).to be_success
  end

  it "kills commands exceeding the timeout and reports status 99" do
    result = described_class.new(timeout: 0.2).run(["sleep", "5"])

    expect(result.status).to eq described_class::TIMEOUT_STATUS
    expect(result).to be_timed_out
  end

  it "reports status 127 for unknown commands" do
    result = runner.run(["/does/not/exist"])

    expect(result.status).to eq described_class::NOT_FOUND_STATUS
    expect(result.stderr.join).to include "No such file"
  end
end

RSpec.describe TestServer::RunCommand do
  subject(:host) { Class.new { include TestServer::RunCommand }.new }

  it "finds executables in PATH" do
    expect(host.which("sh")).to match %r{/sh\z}
  end

  it "returns nil for missing or empty commands" do
    expect(host.which("definitely-not-installed-xyz")).to be_nil
    expect(host.which("")).to be_nil
  end

  it "accepts absolute paths only when executable" do
    expect(host.which("/bin/sh")).to eq "/bin/sh"
    expect(host.which("/etc/hostname")).to be_nil
  end

  it "runs commands with a timeout" do
    expect(host.run_command(%w[echo hi]).stdout).to eq ["hi\n"]
  end
end
