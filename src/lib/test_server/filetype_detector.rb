module TestServer
  # Detects the libmagic file type description ("ASCII text", "PNG image
  # data, ...") using the `file` command. Replaces the unmaintained
  # ruby-filemagic C extension; the output text is the same libmagic result.
  class FiletypeDetector
    include RunCommand

    attr_reader :command

    def initialize(command: which("file"))
      @command = command
    end

    def use(file)
      file.filetype = detect(file)
    end

    private

    def detect(file)
      raise "command \"file\" not found" if command.blank?

      result = run_command([command, "--brief", "--", file.path])
      raise result.stderr.join.strip unless result.success?

      result.stdout.join.strip
    rescue StandardError => e
      Rails.logger.error "#{e.class}: #{e.message}"
      "An error occured while determine file type for \"#{file.name}\"."
    end
  end
end
