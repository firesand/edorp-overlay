# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
# No dev-python/markdownify in GURU covers Python 3.12 together with 3.13 and
# 3.14, and dev-python/magika no longer has 3.12.
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 optfeature

DESCRIPTION="Utility for converting files and documents to Markdown"
HOMEPAGE="
	https://github.com/microsoft/markitdown
	https://pypi.org/project/markitdown/
"
SRC_URI="
	https://github.com/microsoft/markitdown/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.gh.tar.gz
"
S="${WORKDIR}/${P}/packages/markitdown"

LICENSE="MIT Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="docx outlook pdf pptx xls xlsx"

RDEPEND="
	dev-python/beautifulsoup4[${PYTHON_USEDEP}]
	dev-python/charset-normalizer[${PYTHON_USEDEP}]
	dev-python/defusedxml[${PYTHON_USEDEP}]
	>=dev-python/magika-0.6.1[${PYTHON_USEDEP}]
	<dev-python/magika-2[${PYTHON_USEDEP}]
	dev-python/markdownify[${PYTHON_USEDEP}]
	dev-python/requests[${PYTHON_USEDEP}]
	docx? (
		>=dev-python/mammoth-1.12.2[${PYTHON_USEDEP}]
		<dev-python/mammoth-2[${PYTHON_USEDEP}]
		dev-python/lxml[${PYTHON_USEDEP}]
	)
	outlook? ( dev-python/olefile[${PYTHON_USEDEP}] )
	pdf? (
		>=app-text/pdfminer-20251230[${PYTHON_USEDEP}]
		>=dev-python/pdfplumber-0.11.9[${PYTHON_USEDEP}]
	)
	pptx? ( dev-python/python-pptx[${PYTHON_USEDEP}] )
	xls? (
		dev-python/pandas[${PYTHON_USEDEP}]
		dev-python/xlrd[${PYTHON_USEDEP}]
	)
	xlsx? (
		dev-python/openpyxl[${PYTHON_USEDEP}]
		dev-python/pandas[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

DOCS=( README.md ThirdPartyNotices.md )

python_test() {
	local -x GITHUB_ACTIONS=1
	local -x OPENAI_API_KEY=
	local tests=(
		tests/test_module_misc.py::test_stream_info_operations
		tests/test_module_misc.py::test_data_uris
		tests/test_module_misc.py::test_file_uris
		tests/test_module_misc.py::test_input_as_strings
		tests/test_html.py::test_deeply_nested_html_fallback
	)
	# test_convert_local is parametrised by position, and upstream inserts
	# vectors as it adds formats (0.1.9 shifted every index after test.xls), so
	# pick the vectors by file name, each under the USE flag its converter needs.
	local vectors=( test_blog.html test_mskanji.csv test.json test_rss.xml )

	if use docx; then
		vectors+=( test.docx )
		tests+=(
			tests/test_docx.py::test_docx_comments
			tests/test_docx.py::test_docx_equations
		)
	fi
	if use pdf; then
		vectors+=( test.pdf )
		tests+=(
			tests/test_pdf.py::TestPdfTableExtraction::test_borderless_table_extraction
		)
	fi
	if use pptx; then
		vectors+=( test.pptx )
		tests+=( tests/test_module_misc.py::test_exceptions )
	fi
	if use docx && use pptx && use xls && use xlsx; then
		vectors+=( test_files.zip )
	fi

	local vector_ids
	vector_ids=$("${EPYTHON}" - "${vectors[@]}" <<-'EOF'
		import sys
		sys.path.insert(0, "tests")
		from _test_vectors import GENERAL_TEST_VECTORS
		names = [v.filename for v in GENERAL_TEST_VECTORS]
		missing = [n for n in sys.argv[1:] if n not in names]
		sys.exit("test vectors gone: " + " ".join(missing)) if missing else None
		prefix = "tests/test_module_vectors.py::test_convert_local[test_vector"
		print("\n".join(f"{prefix}{names.index(n)}]" for n in sys.argv[1:]))
	EOF
	) || die "could not map the test vectors"
	local -a vector_tests
	readarray -t vector_tests <<< "${vector_ids}"
	tests+=( "${vector_tests[@]}" )

	epytest "${tests[@]}"

	local cli_version
	cli_version=$("${EPYTHON}" -m markitdown --version) || die
	[[ ${cli_version} == *"${PV}"* ]] || die "unexpected CLI version: ${cli_version}"
}

pkg_postinst() {
	optfeature "image and media metadata extraction" ">=media-libs/exiftool-12.24"
}
