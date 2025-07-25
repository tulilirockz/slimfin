FROM quay.io/fedora/fedora-bootc:42

RUN dnf install -y --setopt=install_weak_deps=False \
  iwd \
  adwaita-sans-fonts \
  ModemManager \
  NetworkManager-adsl \
  NetworkManager-openconnect-gnome \
  NetworkManager-openvpn-gnome \
  NetworkManager-ppp \
  NetworkManager-pptp-gnome \
  NetworkManager-ssh-gnome \
  NetworkManager-vpnc-gnome \
  NetworkManager-wwan \
  adobe-source-code-pro-fonts \
  avahi \
  dconf \
  fprintd-pam \
  gdm \
  glib-networking \
  gnome-backgrounds \
  gnome-bluetooth \
  gnome-color-manager \
  gnome-connections \
  gnome-control-center \
  gnome-disk-utility \
  gnome-epub-thumbnailer \
  gnome-initial-setup \
  gnome-remote-desktop \
  gnome-session-wayland-session \
  gnome-settings-daemon \
  gnome-shell \
  gvfs-afc \
  gvfs-afp \
  gvfs-archive \
  gvfs-fuse \
  gvfs-goa \
  gvfs-gphoto2 \
  gvfs-mtp \
  gvfs-smb \
  libsane-hpaio \
  localsearch \
  mesa-dri-drivers \
  nautilus \
  polkit \
  ptyxis \
  rygel \
  sane-backends-drivers-scanners \
  systemd-oomd-defaults \
  tinysparql \
  xdg-desktop-portal \
  xdg-desktop-portal-gnome \
  xdg-desktop-portal-gtk \
  xdg-user-dirs-gtk

RUN dnf install -y dnf5-plugins

RUN dnf -y copr enable ublue-os/packages && \
  dnf -y copr disable ublue-os/packages && \
  dnf -y --enablerepo copr:copr.fedorainfracloud.org:ublue-os:packages swap \
  	fedora-logos bluefin-logos

RUN dnf -y --enablerepo copr:copr.fedorainfracloud.org:ublue-os:packages install \
	  -x bluefin-logos \
	  -x bluefin-readymade-config \
	  ublue-os-just \
	  ublue-os-luks \
	  ublue-os-signing \
	  ublue-os-udev-rules \
	  ublue-os-update-services \
	  ublue-{motd,fastfetch,bling,rebase-helper,setup-services,polkit-rules,brew} \
	  uupd \
	  bluefin-*

# FIXME: remove this once https://github.com/ublue-os/packages/issues/245 is closed
RUN cp -avf /usr/etc/. /etc && rm -rvf /usr/etc

RUN dnf -y copr enable ublue-os/staging && \
  dnf -y copr disable ublue-os/staging && \
  dnf -y --enablerepo copr:copr.fedorainfracloud.org:ublue-os:staging install --setopt=install_weak_deps=False \
	  gnome-shell-extension-{appindicator,blur-my-shell,search-light,logo-menu,gsconnect}

RUN dnf -y copr enable che/nerd-fonts && \
  dnf -y copr disable che/nerd-fonts && \
  dnf -y --enablerepo "copr:copr.fedorainfracloud.org:che:nerd-fonts" install \
	  nerd-fonts

RUN rm -rf /var && \
  mkdir /var \
  ln -s /tmp /var/tmp && \
  bootc container lint
