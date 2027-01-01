#!/bin/sh
# Installs clampd for the dev container's user. Runs as root at build time.
# The binary is downloaded to a file and its SHA-256 checked before it runs;
# a version without a checksum here is refused.
set -eu

VERSION=${VERSION:-0.3.21}
COPILOT=${COPILOT:-false}
UNATTENDED=${UNATTENDED:-false}

case "$VERSION" in
  0.3.21)
    SHA_X86_64=b145bf0129337199a416f0e6eb29d63af311996096bea6bcfae5c8191c0b459e
    SHA_AARCH64=fd1d8b702bcc4c87f474d6f8af95cb6cd88bfbc21fb6803f13d4d5fa96ca86dc ;;
  0.3.20)
    SHA_X86_64=57b44897132b0e6223d1abc7d87ceefd932e7fe2d9994bba44a3b03bc38550c3
    SHA_AARCH64=c3da010fa04e4e722a5cdf7fcb9658cf07d372f7372d0205897da66ccc2b797b ;;
  0.3.19)
    SHA_X86_64=b507deda380514c2308795ad65f2d02b8356bcaedff8e16e874397dfe2f9168b
    SHA_AARCH64=4cf92a3672d7e23e09ca361eb0535713a0840ef8b426dfadb7af5d669670c337 ;;
  0.3.18)
    SHA_X86_64=f86e71990ec7e96d63791fcf9c703c160a70cb04900d92527666d0f506b5bbcf
    SHA_AARCH64=62b4f96af580a7369c597826bcd621e29a3fbaf5feaf16cf9eda66fe1a0dae9f ;;
  0.3.17)
    SHA_X86_64=ec40ebed5b13bf771ac1d7586c32407d0ab3798ee35eb97ea95d21698f75be4c
    SHA_AARCH64=16e5b2eded51348c3aa13e68f8ae2897d36d68e6544baa522787fb5a2b13bf4b ;;
  0.3.16)
    SHA_X86_64=bf765bb62d3842783616efb44f6c6502f5902ada1a3a0e350d37c4713168cbee
    SHA_AARCH64=ef4d1963c5bf0a0b31d0fa3efb48067e06b6e8bf5fdbbc588917f157e8c4f06e ;;
  0.3.15)
    SHA_X86_64=5f547e7350366b559fe9a3ef59e3ebc410e255674f101a07799a16097fa2f59c
    SHA_AARCH64=0b1be19805ffc34a68fdc960a2c446d7da04e27f8a1e24215760b1a90d5bb88f ;;
  0.3.14)
    SHA_X86_64=c6bb076c84df8a23cb44fbff950f81bb3baf5db9c8f3f7ef846bb9000f3209d2
    SHA_AARCH64=98a01edb508d817f9fb122c36d87bbe36a06e75527fc224c12a7ff0dd8247e1e ;;
  0.3.13)
    SHA_X86_64=e03e6b62c35e4aee94377a2088c43d139abd527ffea5e2a3a29a446bc9038a8c
    SHA_AARCH64=6a47dc1f0b3afca9115c8d07bdb5932a3dbadb1f6ae95b0a22b0e901afa7adeb ;;
  0.3.12)
    SHA_X86_64=f2b364f8115ff6f0d322b2f26997be2d6ef663039ee4d372c0d39d6529db4bf4
    SHA_AARCH64=6fd914c0a1819890ade386dfce13ddcfa2ddf42b91f413016e8d8832315402c6 ;;
  0.3.11)
    SHA_X86_64=192e00cca99cae4f2580bb8ee34e450570b95da56d945e472f54f5323bb4d2ef
    SHA_AARCH64=46b69fe6c5908ad4d142e62f442cec5cd4287f6407feafb138561c0e77d808b3 ;;
  0.3.10)
    SHA_X86_64=56aabd445879401c6445cae4278a5958c2b09947ee1448237d13e36596d62b3c
    SHA_AARCH64=9b6cf003fe4bf753b43abba5e1e1490ff6eb8722262a9861644fd10066e958f4 ;;
  0.3.9)
    SHA_X86_64=617285921213cd809c10ba9d16e6b5691902bcb66d44da358a599b5fb375dc3d
    SHA_AARCH64=82dfe5f9474dfff1a3c17fef609c19b9cb36aa70a92d388c186fc92af4b26e03 ;;
  0.3.8)
    SHA_X86_64=2ebfeab28955174d4d6a2ce2a418d232d9d90af8a245249a40ffe065732c13d3
    SHA_AARCH64=74a4c79fcb14b32ef02d523bd16a996104f63625822bf8b74e434acb3232d0a7 ;;
  0.3.7)
    SHA_X86_64=dfe75c31a0488b0ac3d0ffb63973b5105c4a0049b379ee9c107516710d7126e3
    SHA_AARCH64=909eb37a735c815006d4c9d014ba848d38931b8af077b05167ba4ea764b66d55 ;;
  0.3.6)
    SHA_X86_64=e869eb13b0cb211a232adb1da7846f397903d5efc4f7cd3b7ba0573871445fa4
    SHA_AARCH64=b64eaa42ea6e1868f021b3faa87e19b001f09a87f2ba619351c8b0923b04670a ;;
  0.3.5)
    SHA_X86_64=6a27da3957e77072eb440632d8d1660a6f442bb23984bdc9f8d18d25656b0616
    SHA_AARCH64=355a0fae4118f2195df7abf14694a47dd3f325b551279c5eac055656bae5c33e ;;
  *) echo "clampd feature: no checksum for version $VERSION" >&2; exit 1 ;;
esac

case "$(uname -m)" in
  x86_64|amd64) target=x86_64-unknown-linux-musl; sum=$SHA_X86_64 ;;
  aarch64|arm64) target=aarch64-unknown-linux-musl; sum=$SHA_AARCH64 ;;
  *) echo "clampd feature: no build for $(uname -m)" >&2; exit 1 ;;
esac

fetch() {
  if command -v curl >/dev/null 2>&1; then curl -fsSL --proto '=https' -o "$2" "$1"
  elif command -v wget >/dev/null 2>&1; then wget -q -O "$2" "$1"
  else
    if command -v apt-get >/dev/null 2>&1; then
      apt-get update -q && apt-get install -y -q --no-install-recommends ca-certificates curl && rm -rf /var/lib/apt/lists/*
    elif command -v apk >/dev/null 2>&1; then apk add --no-cache ca-certificates curl
    else echo "clampd feature: needs curl or wget" >&2; exit 1; fi
    curl -fsSL --proto '=https' -o "$2" "$1"
  fi
}

tmp=$(mktemp)
fetch "https://github.com/clampd/clampd/releases/download/v${VERSION}/clampd-${VERSION}-${target}" "$tmp"
echo "$sum  $tmp" | sha256sum -c -
install -m 755 "$tmp" /usr/local/bin/clampd
rm -f "$tmp"

user=${_REMOTE_USER:-}
home=${_REMOTE_USER_HOME:-}
if [ -z "$user" ] || [ "$user" = root ]; then
  echo "clampd feature: the container user is root; the hook is installed for root. Run agents as an ordinary user (remoteUser)." >&2
  user=root; home=/root
fi
as_user() { if [ "$user" = root ]; then sh -c "$1"; else su "$user" -s /bin/sh -c "$1"; fi; }

as_user "clampd install"
if [ "$COPILOT" = true ]; then as_user "clampd install --copilot"; fi
as_user "mkdir -p '$home/.clampd/evidence'"
if [ "$UNATTENDED" = true ]; then
  as_user "mkdir -p '$home/.config/clampd' && printf '[profile]\nmode = \"ci\"\n' > '$home/.config/clampd/profile.toml'"
fi
echo "clampd $VERSION installed for $user"
