class Kalisto < Formula
  desc "Local Kubernetes clusters with k3s on Apple containers, Lima and Firecracker"
  homepage "https://cloudflavor.io/kalisto/"
  version "0.1.0-dev.4"
  license "Apache-2.0"

  if OS.mac?
    depends_on arch: :arm64
    # Apple containers back the default macOS cluster and need macOS 26.
    depends_on macos: :tahoe
    depends_on "container"

    url "https://github.com/cloudflavor/kalisto/releases/download/v0.1.0-dev.4/kalisto-v0.1.0-dev.4-macos-arm64.tar.gz"
    sha256 "a6795e531c2e15f806dd97e56ee62ec60b786b3cdc82fb2950070815857e0d6a"
  elsif OS.linux?
    depends_on "curl"
    depends_on "e2fsprogs"
    depends_on "iproute2"
    depends_on "iptables"
    depends_on "jq"
    depends_on "netcat"
    depends_on "openssh"
    depends_on "procps"
    depends_on "slirp4netns"
    depends_on "util-linux"
    depends_on "xz"
    depends_on "zstd"

    resource "firecracker" do
      if Hardware::CPU.arm?
        url "https://github.com/firecracker-microvm/firecracker/releases/download/v1.18.0/firecracker-v1.18.0-aarch64.tgz"
        sha256 "2a6130ff0338901ff9d7fbd73ce046c6b1c6123889dc84a34d678aa53bd0c0c2"
      else
        url "https://github.com/firecracker-microvm/firecracker/releases/download/v1.18.0/firecracker-v1.18.0-x86_64.tgz"
        sha256 "1ac8eec866dd5eea14efecf6323e22b23eea24054545338a5b34bc5bca6623cd"
      end
    end

    if Hardware::CPU.arm?
      url "https://github.com/cloudflavor/kalisto/releases/download/v0.1.0-dev.4/kalisto-v0.1.0-dev.4-linux-arm64.tar.gz"
      sha256 "9d26232ef5a6f29a4e76ad18ec93a58d41c81d5838023cf3d82ce47a4a9c98c3"
    else
      url "https://github.com/cloudflavor/kalisto/releases/download/v0.1.0-dev.4/kalisto-v0.1.0-dev.4-linux-amd64.tar.gz"
      sha256 "7ef2495310c78494ab759cf819aa8d4d2e69029b21dabfbb8b966ac8c404aceb"
    end
  end

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  def install
    bin.install "kalisto"
    return unless OS.linux?

    # Homebrew strips the archive's single top-level directory while staging, so
    # the release binary sits directly in the resource's working directory.
    arch = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    resource("firecracker").stage do
      bin.install Dir["firecracker-v*-#{arch}"].first => "firecracker"
    end
  end

  def caveats
    if OS.mac?
      <<~EOS
        This formula requires macOS 26 or newer because Apple containers back the
        default macOS cluster. Start the service in your login session before
        `kalisto pull` or `kalisto up`:

          container system start
          container system kernel set --recommended

        Older Apple-silicon Macs install the release archive instead and pass
        `--backend lima` explicitly.
      EOS
    else
      <<~EOS
        Kalisto starts prepared Firecracker microVMs. The Firecracker binary from
        this formula is in #{opt_bin}, and the host needs:

          - /dev/kvm accessible to your user
          - a Firecracker-compatible kernel and raw ext4 rootfs
          - KVM modules loaded and CPU virtualization exposed

        Pass the boot artifacts explicitly, for example:

          kalisto pull --addons cni/cilium \
            --firecracker-kernel <kernel> --firecracker-rootfs <rootfs>
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kalisto --version")
  end
end
