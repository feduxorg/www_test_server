require "open3"

module TestServer
  # Runs an external command with a timeout and captures its output.
  #
  # Output is drained by reader threads while the process runs, so commands
  # producing more than a pipe buffer of output cannot dead-lock.
  class CommandRunner
    # Exit status reported when the command was killed due to the timeout.
    TIMEOUT_STATUS = 99
    # Exit status reported when the command could not be started.
    NOT_FOUND_STATUS = 127

    Result = Data.define(:status, :stdout, :stderr) do
      def timed_out? = status == TIMEOUT_STATUS
      def success? = status.zero?
    end

    attr_reader :timeout

    def initialize(timeout:)
      @timeout = timeout
    end

    # @param command [Array<String>, String] argv array (preferred, no shell) or shell string
    # @return [Result] stdout/stderr as arrays of lines
    def run(command)
      Open3.popen3(*Array(command)) do |stdin, out, err, waiter|
        stdin.close
        out_reader = Thread.new { out.readlines }
        err_reader = Thread.new { err.readlines }

        status = if waiter.join(timeout)
                   waiter.value.exitstatus
                 else
                   kill(waiter.pid)
                   waiter.join
                   TIMEOUT_STATUS
                 end

        Result.new(status: status, stdout: out_reader.value, stderr: err_reader.value)
      end
    rescue Errno::ENOENT, Errno::EACCES => e
      Result.new(status: NOT_FOUND_STATUS, stdout: [], stderr: [e.message])
    end

    private

    def kill(pid)
      Process.kill("KILL", pid)
    rescue Errno::ESRCH
      nil
    end
  end
end
