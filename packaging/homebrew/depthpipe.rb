class Depthpipe < Formula
  desc "Render 2D to stereo 3D and convert MV-HEVC spatial video on Metal"
  homepage "https://github.com/raydeoliveira/depthpipe"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    version "0.3.0"
    url "https://github.com/raydeoliveira/depthpipe/releases/download/v0.3.0/depthpipe-0.3.0-macos-arm64.tar.gz"
    sha256 "735893cdeab0102a4afb964b16c7c23cedb99dc3083ec7e8c768e2d5484b7732"
  end

  on_linux do
    depends_on arch: :x86_64
    version "0.2.3"
    url "https://github.com/raydeoliveira/depthpipe/releases/download/v0.2.3/depthpipe-0.2.3-linux-x86_64.tar.gz"
    sha256 "c8b471f30836f23d07c2a424369edb980f88193acbfe0147a1f08143a5f8d5fc"
  end

  def install
    bin.install "depthpipe"
    pkgshare.install "vulkan-layer" if File.exist?("vulkan-layer")
    pkgshare.install "docs/depth-map-example"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "depthpipe #{version}", shell_output("#{bin}/depthpipe --version")
    describe_json = shell_output("#{bin}/depthpipe --describe")
    assert_match "\"schema_version\":1", describe_json
    assert_match "cyberpunk-2077", shell_output("#{bin}/depthpipe profile --app 1091500 --json")
    assert_match "\"depth_source\":\"input-depth\"", shell_output("#{bin}/depthpipe render --fixture depth-map --dry-run --json")
    assert_match "\"is_mv_hevc\":true", shell_output("#{bin}/depthpipe inspect --fixture spatial --json")
  end
end
