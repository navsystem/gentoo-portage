# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson xdg flag-o-matic toolchain-funcs plocale git-r3

DESCRIPTION="DeaDBeeF is a modular audio player similar to foobar2000"
HOMEPAGE="https://deadbeef.sourceforge.io/"

EGIT_REPO_URI="https://github.com/DeaDBeeF-Player/deadbeef.git"

LICENSE="
	GPL-2
	LGPL-2.1
	MIT
	wavpack? ( BSD )
"
SLOT="0"
KEYWORDS="amd64 ~riscv x86"
IUSE="aac alsa cdda converter dts ffmpeg flac +hotkeys lastfm libretro libsamplerate mp3 musepack nls notify +nullout opus oss pulseaudio pipewire sc68 shellexec +supereq vorbis wavpack zip"

REQUIRED_USE="
	|| ( alsa oss pulseaudio pipewire nullout )
"

DEPEND="
	>=app-accessibility/at-spi2-core-2.46.0
	dev-libs/glib:2
	dev-libs/jansson:=
	dev-libs/libdispatch
	media-libs/harfbuzz:=
	net-misc/curl
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/pango
	aac? ( media-libs/faad2 )
	alsa? ( media-libs/alsa-lib )
	cdda? (
		dev-libs/libcdio:=
		media-libs/libcddb
		media-sound/cdparanoia
	)
	dts? ( media-libs/libdca )
	ffmpeg? ( media-video/ffmpeg:= )
	flac? (
		media-libs/flac:=
		media-libs/libogg
	)
	libsamplerate? ( media-libs/libsamplerate )
	mp3? ( media-sound/mpg123-base )
	musepack? ( media-sound/musepack-tools )
	nls? ( virtual/libintl )
	notify? ( sys-apps/dbus )
	opus? ( media-libs/opusfile )
	pulseaudio? ( media-libs/libpulse )
	pipewire? ( media-video/pipewire:= )
	sc68? ( sys-libs/zlib )
	vorbis? ( media-libs/libvorbis )
	wavpack? ( media-sound/wavpack )
	zip? (
		dev-libs/libzip:=
		sys-libs/zlib
	)
"

RDEPEND="
	!media-sound/deadbeef-mpris2-plugin
	${DEPEND}
"

# Upstream master uses Meson; the Autotools-only patches remain for release ebuilds.
BDEPEND="
	dev-build/meson
	dev-build/ninja
	llvm-core/clang
	nls? ( >=sys-devel/gettext-0.21 )
	llvm-core/llvm
	virtual/pkgconfig
"

src_prepare() {
	default

	drop_from_linguas() {
		sed "/${1}/d" -i "${S}/po/LINGUAS" || die
	}

	if use nls; then
		plocale_for_each_disabled_locale drop_from_linguas || die
	fi
}

src_configure () {
	if ! tc-is-clang; then
		AR=llvm-ar
		CC=${CHOST}-clang
		CXX=${CHOST}-clang++
		NM=llvm-nm
		RANLIB=llvm-ranlib

		strip-unsupported-flags
	fi

	export HOST_CC="$(tc-getBUILD_CC)"
	export HOST_CXX="$(tc-getBUILD_CXX)"
	tc-export CC CXX LD AR NM OBJDUMP RANLIB PKG_CONFIG

	local emesonargs=(
		-Dstaticlink=false
		-Dportable=false
		-Dtests=disabled
		-Dgtk2=disabled
		-Dgtk3=enabled
		-Dcoreaudio=disabled
		-Dportaudio=disabled
		-Dwaveout=disabled
		-Ddefault_gui_plugin=GTK3

		-Dadplug=disabled
		-Dalac=disabled
		-Ddumb=disabled
		-Dffap=disabled
		-Dgme=disabled
		-Dlibmad=disabled
		-Dmms=disabled
		-Dmono2stereo=disabled
		-Dpsf=disabled
		-Dshn=disabled
		-Dsid=disabled
		-Dsndfile=disabled
		-Dsoundtouch=disabled
		-Dtta=disabled
		-Dvtx=disabled
		-Dwildmidi=disabled
		-Dwma=disabled

		$(meson_feature aac)
		$(meson_feature alsa)
		$(meson_feature cdda)
		$(meson_feature cdda cdda_paranoia)
		$(meson_feature converter)
		$(meson_feature dts dca)
		$(meson_feature ffmpeg)
		$(meson_feature flac)
		$(meson_feature hotkeys)
		$(meson_feature lastfm lfm)
		$(meson_feature libretro)
		$(meson_feature libsamplerate src)
		$(meson_feature mp3)
		$(meson_feature mp3 libmpg123)
		$(meson_feature musepack)
		$(meson_feature notify)
		$(meson_feature nullout)
		$(meson_feature opus)
		$(meson_feature oss)
		$(meson_feature pipewire)
		$(meson_feature pulseaudio pulse)
		$(meson_feature sc68)
		$(meson_feature shellexec)
		$(meson_feature shellexec shellexecui)
		$(meson_feature supereq)
		$(meson_feature vorbis)
		$(meson_feature wavpack)
		$(meson_feature zip vfs_zip)
		$(meson_use nls)

		-Dm3u=enabled
		-Dmedialib=enabled
		-Dmpris=enabled
		-Dlyrics=enabled
		-Dpltbrowser=enabled
		-Drgscanner=enabled
		-Dvfs_curl=enabled
		-Dartwork=enabled
		-Dartwork_network=enabled
	)

	meson_src_configure
}

src_install() {
	meson_src_install

	# if compressed, help doesn't work
	docompress -x /usr/share/doc/${PN}
}
