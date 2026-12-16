class Unrar < Formula
  desc "Extract, view, and test RAR archives"
  homepage "https://www.rarlab.com/"
  url "https://www.rarlab.com/rar/unrarsrc-7.3.3.tar.gz"
  sha256 "d4221a218c58be33154e0aba4249b6f5eb022e9f72fa7ba3d61906f63be8c970"

  livecheck do
    url "https://www.rarlab.com/rar_add.htm"
    regex(/href=.*?unrarsrc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/gromgit/new-life"
    manifest_sha256 "e7bdff5825daf058e2e09365cb36078a9a01a569853637488c932839f4728134"
    sha256 cellar: :any, arm64_golden_gate: "3174423d5d292b6762e3555d073dbda3ae5048a4bc37a3abf456e3ad3f8d3556"
    sha256 cellar: :any, arm64_tahoe:       "9addd4b8e7baf787448bf07fbff3eaf29d4607d02f5e90f7a63356465b27bbdf"
    sha256 cellar: :any, arm64_sequoia:     "24a0ae484477bb9454003109ff718a993aa0af5be909b4996bc36a59b1249522"
    sha256 cellar: :any, arm64_linux:       "918aca6b0613f244f776708d66fd4ceb57e4e54ff1070793b49164ca432b8a7e"
    sha256 cellar: :any, x86_64_linux:      "565c9b38b01478d0935fe29d1d640e55ff4ddcc2888f77d2622f14ee7e0cad0a"
  end

  def install
    # upstream doesn't particularly care about their unix targets,
    # so we do the dirty work of renaming their shared objects to
    # dylibs for them.
    inreplace "makefile", "libunrar.so", "libunrar.dylib" if OS.mac?

    system "make"
    bin.install "unrar"

    # Explicitly clean up for the library build to avoid an issue with an
    # apparent implicit clean which confuses the dependencies.
    system "make", "clean"
    system "make", "lib"
    lib.install shared_library("libunrar")
  end

  test do
    contentpath = "directory/file.txt"
    rarpath = testpath/"archive.rar"
    data =  "UmFyIRoHAM+QcwAADQAAAAAAAACaCHQggDIACQAAAAkAAAADtPej1LZwZE" \
            "QUMBIApIEAAGRpcmVjdG9yeVxmaWxlLnR4dEhvbWVicmV3CsQ9ewBABwA="

    rarpath.write data.unpack1("m")
    assert_equal contentpath, `#{bin}/unrar lb #{rarpath}`.strip
    assert_equal 0, $CHILD_STATUS.exitstatus

    system bin/"unrar", "x", rarpath, testpath
    assert_equal "Homebrew\n", (testpath/contentpath).read
  end
end
