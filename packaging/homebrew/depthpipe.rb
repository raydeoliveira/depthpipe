class Depthpipe < Formula
  desc "Render 2D to stereo 3D and convert MV-HEVC spatial video on Metal"
  homepage "https://github.com/raydeoliveira/depthpipe"
  version "0.2.1"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/depthpipe/releases/download/v0.2.1/depthpipe-0.2.1-macos-arm64.tar.gz"
    sha256 "a30c34ae35f6949bf67ebb7444d9b3a0f0782e5e19f70a6a4eecc2c916b1e136"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/depthpipe/releases/download/v0.2.1/depthpipe-0.2.1-linux-x86_64.tar.gz"
    sha256 "38a27de0cff4f15198c1a208bf8d9e93953ea43ee86f06998b7c8b4c87261155"
  end

  def install
    bin.install "depthpipe"
    pkgshare.install "vulkan-layer" if File.exist?("vulkan-layer")
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "depthpipe 0.2.1", shell_output("#{bin}/depthpipe --version")
    describe_json = shell_output("#{bin}/depthpipe --describe")
    assert_match "\"schema_version\":1", describe_json
    assert_match "cyberpunk-2077", shell_output("#{bin}/depthpipe profile --app 1091500 --json")
  end
end
