class Depthpipe < Formula
  desc "Render 2D to stereo 3D and convert MV-HEVC spatial video on Metal"
  homepage "https://github.com/raydeoliveira/depthpipe"
  version "0.2.0"
  license :cannot_represent

  depends_on arch: :arm64
  depends_on macos: :sonoma

  url "https://github.com/raydeoliveira/depthpipe/releases/download/v0.2.0/depthpipe-0.2.0-macos-arm64.tar.gz"
  # Placeholder until the 0.2.0 tarball is built: the release pipeline replaces this sha256 line.
  sha256 "566c3ffea51a70e0b2dd289c97c5ad89f3916478666bdc64b58e79adef444a49"

  def install
    bin.install "depthpipe"
    pkgshare.install "vulkan-layer"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "depthpipe 0.2.0", shell_output("#{bin}/depthpipe --version")
    describe_json = shell_output("#{bin}/depthpipe --describe")
    assert_match "\"schema_version\":1", describe_json
    assert_match "cyberpunk-2077", shell_output("#{bin}/depthpipe profile --app 1091500 --json")
  end
end
