{
  python3Packages,
  fetchurl,
  lib,
  stdenv,
  autoPatchelfHook,
  addDriverRunpath,
  libx11,
  libxext,
  libxcb,
}:
python3Packages.buildPythonPackage rec {
  pname = "comfy-angle";
  version = "0.1.0";
  format = "wheel";

  src =
    let
      system = stdenv.hostPlatform.system;
      wheelInfo = {
        x86_64-linux = {
          url = "https://files.pythonhosted.org/packages/94/79/09033953c3f2ef3d31e7cd626e01db9cdd2760a50bb22b83fa6aef32561e/comfy_angle-0.1.0-py3-none-manylinux_2_28_x86_64.whl";
          hash = "sha256-L00X6YQ1PTfSR/r0c6+6vbmGP8OvPgIG+7fYK9wjrGc=";
        };
        aarch64-linux = {
          url = "https://files.pythonhosted.org/packages/65/1d/87298bb1935268c63bc27d24487b5e40f58e74da3138e122123ce6b052cb/comfy_angle-0.1.0-py3-none-manylinux_2_28_aarch64.whl";
          hash = "sha256-RFRp23i1y5W1jZ4HwAIFkK29yQ1MkVr5lD5v73eY9iY=";
        };
      };
    in
    fetchurl wheelInfo.${system};

  # Make it dynamically linked with patchelf
  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    libx11
    libxext
    libxcb
  ];

  # ANGLE statically links the Vulkan loader, which looks for the driver's ICD
  # manifests in XDG_DATA_DIRS. Without them, it fails with
  # VK_ERROR_INCOMPATIBLE_DRIVER.
  postInstall = ''
    cat >> $out/${python3Packages.python.sitePackages}/comfy_angle/__init__.py <<EOF

    os.environ["XDG_DATA_DIRS"] = os.pathsep.join(
        [os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share", "${addDriverRunpath.driverLink}/share"]
    )
    EOF
  '';

  pythonImportsCheck = [ "comfy_angle" ];
}
