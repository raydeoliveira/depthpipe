class Depthpipe < Formula
  desc "Render 2D to stereo 3D and convert MV-HEVC spatial video on Metal"
  homepage "https://github.com/raydeoliveira/depthpipe"
  version "0.2.2"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/depthpipe/releases/download/v0.2.2/depthpipe-0.2.2-macos-arm64.tar.gz"
    sha256 "63935abda1e2ccca2b6857541a39441ef1f1e38d45f1a1d1a01a1fea313e59b6"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/depthpipe/releases/download/v0.2.2/depthpipe-0.2.2-linux-x86_64.tar.gz"
    sha256 "8b4ab34b58a6a7b5b69a1bb6e8f288f3d0415d562d51cb70703e56057636e3ec"
  end

  def install
    bin.install "depthpipe"
    pkgshare.install "vulkan-layer" if File.exist?("vulkan-layer")
    pkgshare.install "docs/depth-map-example"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "depthpipe 0.2.2", shell_output("#{bin}/depthpipe --version")
    describe_json = shell_output("#{bin}/depthpipe --describe")
    assert_match "\"schema_version\":1", describe_json
    assert_match "cyberpunk-2077", shell_output("#{bin}/depthpipe profile --app 1091500 --json")
    assert_match "\"depth_source\":\"input-depth\"", shell_output("#{bin}/depthpipe render --fixture depth-map --dry-run --json")
    assert_match "\"is_mv_hevc\":true", shell_output("#{bin}/depthpipe inspect --fixture spatial --json")
  end
end
