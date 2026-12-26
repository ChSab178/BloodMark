Name: bloodmark
Version: 0.1.0
Release: 4
Summary: Native local Markdown editor
License: LicenseRef-Bloodmark-Development AND MIT AND OFL-1.1
ExclusiveArch: x86_64
Requires: vulkan-loader
AutoReqProv: no
Requires: glibc >= 2.38, libxcb, libwayland-client.so.0()(64bit), libxkbcommon, harfbuzz, fontconfig, freetype, libgcc

%description
Bloodmark native development build for local testing.

%install
mkdir -p %{buildroot}
cp -a %{stage}/usr %{buildroot}/

%files
/usr/lib/bloodmark
/usr/bin/bloodmark
/usr/share/applications/bloodmark.desktop
/usr/share/icons/hicolor/scalable/apps/bloodmark.svg
