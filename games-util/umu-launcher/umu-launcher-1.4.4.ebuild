# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..15} )
DISTUTILS_USE_PEP517=hatchling

inherit distutils-r1 cargo

DESCRIPTION="Unified launcher for Windows games on Linux"
HOMEPAGE="https://github.com/Open-Wine-Components/umu-launcher"
SRC_URI="https://github.com/Open-Wine-Components/umu-launcher/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"

# Зависимости, необходимые для сборки (Rust, Python, и т.д.)
BDEPEND="
    app-text/scdoc
    virtual/rust
    dev-python/hatchling
    dev-python/installer
    dev-python/build
"

# Зависимости, необходимые во время выполнения
RDEPEND="
    dev-python/pyyaml
    dev-python/pyxdg
    dev-python/urllib3
    dev-python/filelock
    dev-python/pywin32
    dev-python/pyzstd
    dev-python/pyxlib
    dev-python/xxhash
    dev-python/cbor2
"

# Указываем, что проект использует Cargo (Rust)
# Это заставит portage использовать cargo для сборки Rust-компонентов
RUST_MIN_VER="1.85"

# Для сборки используется Makefile, который генерируется configure.sh
# Мы можем переопределить src_compile, чтобы вызвать make напрямую
src_compile() {
    # Генерируем Makefile с указанием префикса установки
    ./configure.sh --prefix="${EPREFIX}/usr" || die "configure failed"
    
    # Запускаем сборку
    emake || die "make failed"
}

src_install() {
    # Устанавливаем файлы через make install с указанием DESTDIR
    emake DESTDIR="${D}" install || die "make install failed"
    
    # Устанавливаем документацию, если она есть
    dodoc README.md
}
