# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake git-r3 xdg

DESCRIPTION="Cataloger for LibRusEc and Flibusta book libraries"
HOMEPAGE="https://github.com/petrovvlad/freeLib"

EGIT_REPO_URI="https://github.com/petrovvlad/freeLib.git"
EGIT_BRANCH="master"
EGIT_SUBMODULES=( '*' )

SEVENZIP_PV="26.01"
SEVENZIP_NO_DOT_PV=$(ver_rs 1- '' "${SEVENZIP_PV}")
SRC_URI="https://github.com/ip7z/7zip/releases/download/${SEVENZIP_PV}/7z${SEVENZIP_NO_DOT_PV}-src.tar.xz -> 7z${SEVENZIP_NO_DOT_PV}-src.tar.xz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS=""
IUSE="djvu pdf"

DEPEND="
	dev-libs/quazip
	dev-libs/qtkeychain
	dev-cpp/tbb
	dev-qt/qtbase:6=[gui,widgets,network,sqlite]
	dev-qt/qtsvg:6
	dev-qt/qtwebsockets:6
	dev-qt/qthttpserver:6
	djvu? ( app-text/djvu )
	pdf? ( app-text/poppler[qt6] )
"
RDEPEND="${DEPEND}"
BDEPEND="dev-qt/qttools:6"

src_unpack() {
	git-r3_src_unpack
	mkdir -p "${WORKDIR}/7zip-src" || die
	tar -xf "${DISTDIR}/7z${SEVENZIP_NO_DOT_PV}-src.tar.xz" \
		-C "${WORKDIR}/7zip-src" || die
	[[ -d "${WORKDIR}/7zip-src/CPP" ]] || die "7-Zip source extraction failed: CPP/ not found"
}

src_prepare() {
    cmake_src_prepare

    # Заменяем Dependencies.cmake, но сохраняем определение filesystem_lib, необходимое bit7z
    cat > "${S}/src/bit7z/cmake/Dependencies.cmake" <<'EOF'
# Patched for offline Gentoo build: CPM disabled, using custom 7-Zip source.
# Minimal stub to satisfy bit7z's internal target_link_libraries(filesystem_lib).
# std::filesystem is available on this system (Standard filesystem: YES),
# so filesystem_lib can be an empty INTERFACE library.

add_library(filesystem_lib INTERFACE IMPORTED)

# 7-zip is resolved via BIT7Z_CUSTOM_7ZIP_PATH in the parent CMakeLists.txt.
# No CPM download is performed.
EOF
}

src_configure() {
	local mycmakeargs=(
		-DBIT7Z_CUSTOM_7ZIP_PATH="${WORKDIR}/7zip-src"
	)
	cmake_src_configure
}