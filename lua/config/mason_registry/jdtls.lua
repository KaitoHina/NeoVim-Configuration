-- Pin the last tested Java 21-compatible JDTLS release. The upstream archive
-- checksum is 90627c9f03704dbb404f37651625d0751c078ab7534246023d53adcea1411b91.
local archive = "https://download.eclipse.org/jdtls/milestones/1.55.0/jdt-language-server-1.55.0-202601131729.tar.gz"

return {
  name = "jdtls",
  description = "Java language server",
  homepage = "https://github.com/eclipse/eclipse.jdt.ls",
  licenses = { "EPL-2.0" },
  languages = { "Java" },
  categories = { "LSP" },
  source = {
    id = "pkg:generic/eclipse/eclipse.jdt.ls@v1.55.0",
    download = {
      {
        target = "darwin_arm64",
        files = { ["jdtls.tar.gz"] = archive, ["lombok.jar"] = "https://projectlombok.org/downloads/lombok.jar" },
        config = "config_mac_arm/",
      },
      {
        target = "darwin_x64",
        files = { ["jdtls.tar.gz"] = archive, ["lombok.jar"] = "https://projectlombok.org/downloads/lombok.jar" },
        config = "config_mac/",
      },
      {
        target = "linux_arm64",
        files = { ["jdtls.tar.gz"] = archive, ["lombok.jar"] = "https://projectlombok.org/downloads/lombok.jar" },
        config = "config_linux_arm/",
      },
      {
        target = "linux",
        files = { ["jdtls.tar.gz"] = archive, ["lombok.jar"] = "https://projectlombok.org/downloads/lombok.jar" },
        config = "config_linux/",
      },
      {
        target = "win",
        files = { ["jdtls.tar.gz"] = archive, ["lombok.jar"] = "https://projectlombok.org/downloads/lombok.jar" },
        config = "config_win/",
      },
    },
  },
  bin = { jdtls = "python:bin/jdtls" },
  share = {
    ["jdtls/lombok.jar"] = "lombok.jar",
    ["jdtls/plugins/"] = "plugins/",
    ["jdtls/plugins/org.eclipse.equinox.launcher.jar"] = "plugins/org.eclipse.equinox.launcher_1.7.100.v20251111-0406.jar",
    ["jdtls/config/"] = "{{source.download.config}}",
  },
  neovim = { lspconfig = "jdtls" },
}
