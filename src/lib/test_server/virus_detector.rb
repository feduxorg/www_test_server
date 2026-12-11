module TestServer
  # Scans a file with ClamAV's `clamdscan` and stores the result in
  # `file.virus_id` (virus name, "No virus found" or an error description).
  #
  # `--stream` sends the file content over the clamd socket, so the scan also
  # works when clamd runs in another container without access to our files.
  class VirusDetector
    include RunCommand

    TIMEOUT = 60

    attr_reader :command, :timeout

    def initialize(command: which("clamdscan"), timeout: TIMEOUT)
      @command = command
      @timeout = timeout
    end

    def use(file)
      file.virus_id = scan(file)
    end

    private

    def scan(file)
      if command.blank?
        return "Scan commands \"clamdscan\" and \"clamscan\" not found. " \
               "File \"#{file.name}\" could not be scanned."
      end

      result = run_command([command, "--stream", "--no-summary", file.path], timeout: timeout)

      return "Timeout \"#{timeout}\" reached before finishing scan." if result.timed_out?
      return "Scan failed due to error: #{extract_error(result.stdout)}" if result.stdout.first.to_s.include?("ERROR")
      return "Scan failed due to error: #{extract_error(result.stderr)}" if result.stderr.first.to_s.include?("ERROR")

      # man clamdscan: exit status 1 => virus found
      return extract_virus_id(result.stdout) if result.status == 1

      "No virus found"
    end

    def extract_error(lines)
      lines.first.to_s.chomp.split(":").last.to_s.strip
    end

    def extract_virus_id(lines)
      lines.first.to_s[/^[^:]+:\s([[:alnum:]._-]+)/, 1]
    end
  end
end
