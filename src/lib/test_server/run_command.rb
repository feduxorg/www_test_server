module TestServer
  # Mixin for classes shelling out to external tools (clamdscan, file).
  module RunCommand
    def run_command(command, timeout: 5)
      CommandRunner.new(timeout: timeout).run(command)
    end

    # Returns the absolute path of an executable found in PATH, or nil.
    def which(cmd, paths: ENV.fetch("PATH", "").split(File::PATH_SEPARATOR))
      return nil if cmd.to_s.empty?

      if File.absolute_path?(cmd.to_s)
        return File.executable?(cmd.to_s) ? cmd.to_s : nil
      end

      paths.map { |dir| File.join(dir, cmd.to_s) }
           .find { |candidate| File.file?(candidate) && File.executable?(candidate) }
    end
  end
end
