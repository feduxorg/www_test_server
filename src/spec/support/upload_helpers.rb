module UploadHelpers
  EICAR = 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'.freeze

  # A real ActionDispatch upload backed by a temp copy of the given content.
  def uploaded_file(content = "hello world\n", filename: "file.txt", content_type: "text/plain")
    tempfile = Tempfile.new(["upload", File.extname(filename)])
    tempfile.binmode
    tempfile.write(content)
    tempfile.rewind
    ActionDispatch::Http::UploadedFile.new(tempfile: tempfile, filename: filename, type: content_type)
  end

  # Writes an executable shell script and returns its path.
  def fake_command(body, dir: Dir.mktmpdir)
    path = File.join(dir, "fake-command")
    File.write(path, "#!/bin/sh\n#{body}\n")
    File.chmod(0o755, path)
    path
  end
end

RSpec.configure do |config|
  config.include UploadHelpers
end
