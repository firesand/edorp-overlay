# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	accesskit@0.25.2
	accesskit_atspi_common@0.21.1
	accesskit_consumer@0.39.2
	accesskit_ios@0.2.2
	accesskit_macos@0.27.2
	accesskit_unix@0.24.1
	accesskit_windows@0.35.2
	accesskit_winit@0.34.2
	adler2@2.0.1
	aes@0.8.4
	aes@0.9.4
	ahash@0.8.12
	aho-corasick@1.1.5
	alloc-no-stdlib@2.0.4
	alloc-no-stdlib@3.0.0
	alloc-stdlib@0.2.4
	alloc-stdlib@0.3.0
	alloca@0.4.0
	allocator-api2@0.2.21
	ambient-authority@0.0.2
	android-activity@0.6.1
	android-build@0.1.4
	android-properties@0.2.2
	android_system_properties@0.1.6
	anes@0.1.6
	annotate-snippets@0.11.5
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	anyhow@1.0.104
	arboard@3.7.0
	arrayref@0.3.9
	arrayvec@0.7.8
	as-raw-xcb-connection@1.0.1
	ash@0.38.0+1.3.281
	async-broadcast@0.7.2
	async-channel@2.5.0
	async-executor@1.14.1
	async-fs@2.3.0
	async-io@2.6.0
	async-lock@3.5.0
	async-process@2.5.0
	async-recursion@1.2.0
	async-signal@0.2.14
	async-task@4.7.1
	async-trait@0.1.92
	atomic-waker@1.1.2
	atspi-common@0.13.0
	atspi-proxies@0.13.0
	atspi@0.29.0
	autocfg@1.5.1
	aws-lc-rs@1.20.0
	aws-lc-sys@0.48.0
	base64@0.22.1
	base64@0.23.1
	base64ct@1.8.3
	bindgen@0.72.1
	bit-set@0.10.0
	bit-set@0.11.1
	bit-vec@0.10.2
	bit-vec@0.9.1
	bit_field@0.10.4
	bitflags@1.3.2
	bitflags@2.13.2
	blake3@1.8.7
	block-buffer@0.10.4
	block-buffer@0.12.1
	block-padding@0.3.3
	block2@0.5.1
	block2@0.6.2
	block@0.1.6
	blocking@1.7.0
	borsh-derive@1.8.1
	borsh@1.8.1
	brotli-decompressor@5.0.3
	brotli-decompressor@6.3.2
	brotli@8.0.4
	brotli@9.1.3
	bumpalo@3.20.3
	bytecount@0.6.9
	bytemuck@1.25.2
	bytemuck_derive@1.12.1
	byteorder-lite@0.1.0
	byteorder@1.5.1
	bytes@1.12.1
	calendrical_calculations@0.2.4
	calloop-wayland-source@0.3.0
	calloop-wayland-source@0.4.1
	calloop@0.13.0
	calloop@0.14.5
	cap-primitives@4.0.3
	cap-std@4.0.3
	cap@0.1.2
	cast@0.3.0
	cbc@0.1.2
	cc@1.11.1
	cesu8@1.1.0
	cexpr@0.6.0
	cfg-expr@0.20.10
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	cgl@0.3.2
	chacha20@0.10.2
	chrono@0.4.45
	ciborium-io@0.2.2
	ciborium-ll@0.2.2
	ciborium@0.2.2
	cipher@0.4.4
	cipher@0.5.2
	clang-sys@1.9.1
	clap@4.6.7
	clap_builder@4.6.7
	clap_complete@4.6.11
	clap_derive@4.6.7
	clap_lex@1.1.1
	clap_mangen@0.3.3
	clipboard-win@5.4.3
	cmake@0.1.58
	cmov@0.5.4
	cobs@0.3.0
	codespan-reporting@0.13.1
	color@0.3.3
	color_quant@1.1.0
	colorchoice@1.0.5
	colored@2.2.0
	combine@4.6.9
	concurrent-queue@2.5.0
	const-oid@0.10.3
	constant_time_eq@0.4.2
	constant_time_eq@0.6.1
	cookie-factory@0.3.3
	core-foundation-sys@0.8.7
	core-foundation@0.10.1
	core-foundation@0.9.4
	core-graphics-types@0.1.3
	core-graphics2@0.6.1
	core-graphics@0.23.2
	core_detect@1.0.0
	core_maths@0.1.1
	cpubits@0.1.1
	cpufeatures@0.2.17
	cpufeatures@0.3.1
	crc32fast@1.5.5
	criterion-plot@0.8.2
	criterion@0.8.2
	crossbeam-channel@0.5.17
	crossbeam-deque@0.8.8
	crossbeam-epoch@0.9.21
	crossbeam-utils@0.8.23
	crunchy@0.2.4
	crypto-common@0.1.7
	crypto-common@0.2.2
	ctutils@0.4.9
	cursor-icon@1.2.0
	curve25519-dalek-derive@0.1.1
	curve25519-dalek@5.1.0
	darling@0.24.1
	darling_core@0.24.1
	darling_macro@0.24.1
	data-url@0.3.2
	dbus-secret-service@4.2.1
	dbus@0.9.12
	der@0.8.3
	deranged@0.5.9
	dify@0.8.0
	digest@0.10.7
	digest@0.11.3
	dirs-sys@0.5.0
	dirs@7.0.0
	dispatch2@0.3.1
	dispatch@0.2.0
	displaydoc@0.2.7
	dlib@0.5.3
	document-features@0.2.12
	downcast-rs@1.2.1
	dpi@0.1.2
	drm-ffi@0.9.1
	drm-fourcc@2.2.0
	drm-sys@0.8.1
	drm@0.14.1
	drm@0.15.0
	dunce@1.0.5
	dyn-clone@1.0.20
	ecb@0.1.2
	ed25519-dalek@3.0.0
	ed25519@3.0.0
	either@1.19.0
	embedded-io@0.4.0
	embedded-io@0.6.1
	encoding_rs@0.8.44
	endi@1.1.1
	enum-map-derive@1.0.1
	enum-map@3.1.0
	enumflags2@0.7.12
	enumflags2_derive@0.7.12
	enumn@0.1.14
	equivalent@1.0.3
	errno@0.3.14
	error-code@3.4.0
	escape8259@0.5.4
	euclid@0.22.14
	event-listener-strategy@0.5.4
	event-listener@5.4.2
	exacl@0.13.0
	exr@1.74.3
	fastrand@2.5.0
	fax@0.2.7
	fdeflate@0.3.7
	fearless_simd@0.4.1
	fiat-crypto@0.3.0
	filetime@0.2.29
	find-msvc-tools@0.1.15
	fixed_decimal@0.7.3
	fixedbitset@0.5.9
	flate2@1.1.11
	float-cmp@0.9.0
	fmt-derive-proc@0.1.2
	fmt-derive@0.1.2
	fmv-macos-events@0.1.0
	fnv@1.0.7
	foldhash@0.1.5
	foldhash@0.2.0
	font-types@0.11.3
	font-types@0.12.7
	fontconfig-parser@0.5.8
	fontdb@0.24.0
	fontique@0.11.1
	foreign-types-macros@0.2.4
	foreign-types-shared@0.3.1
	foreign-types@0.5.0
	form_urlencoded@1.2.2
	fs-set-times@0.20.3
	futures-channel@0.3.34
	futures-core@0.3.34
	futures-executor@0.3.34
	futures-io@0.3.34
	futures-lite@2.6.1
	futures-macro@0.3.34
	futures-sink@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	futures@0.3.34
	gbm-sys@0.4.0
	gbm@0.18.0
	generic-array@0.14.7
	gethostname@1.1.0
	getopts@0.2.24
	getrandom@0.2.17
	getrandom@0.3.4
	getrandom@0.4.3
	gif@0.14.2
	gl@0.14.0
	gl_generator@0.14.0
	glifo@0.1.1
	glifo@0.3.0
	glob@0.3.4
	glow@0.17.0
	glutin-winit@0.5.0
	glutin@0.32.3
	glutin_egl_sys@0.7.1
	glutin_glx_sys@0.6.1
	glutin_wgl_sys@0.6.1
	gpu-allocator@0.28.0
	guillotiere@0.7.0
	half@2.7.1
	harfrust@0.12.0
	harfrust@0.13.3
	hashbrown@0.15.5
	hashbrown@0.16.1
	hashbrown@0.17.1
	hayro-ccitt@0.3.0
	hayro-cmap@0.1.1
	hayro-jpeg2000@0.3.5
	hayro-postscript@0.2.0
	heck@0.5.0
	heic-rs@0.1.4
	hermit-abi@0.5.3
	hex@0.4.3
	hkdf@0.12.4
	hmac@0.12.1
	hmac@0.13.0
	http-body-util@0.1.5
	http-body@1.1.0
	http@1.5.0
	httparse@1.10.1
	hybrid-array@0.4.15
	hyper-rustls@0.27.11
	hyper-util@0.1.22
	hyper@1.13.1
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.65
	icu_calendar@2.3.0
	icu_collator@2.3.1
	icu_collections@2.3.0
	icu_datetime@2.3.0
	icu_decimal@2.3.0
	icu_locale_core@2.3.0
	icu_locale_fallback@2.3.0
	icu_locale_fallback_data@2.3.0
	icu_normalizer@2.3.0
	icu_normalizer_data@2.3.0
	icu_pattern@0.5.1
	icu_plurals@2.3.0
	icu_properties@2.3.0
	icu_properties_data@2.3.0
	icu_provider@2.3.1
	icu_provider_adapters@2.3.0
	icu_provider_blob@2.3.0
	icu_segmenter@2.3.0
	icu_segmenter_data@2.3.0
	icu_time@2.3.0
	ident_case@1.0.1
	idna@1.1.0
	idna_adapter@1.2.2
	image-webp@0.2.4
	image@0.25.10
	imagesize@0.13.0
	imagesize@0.15.0
	indexmap@2.14.2
	inotify-sys@0.1.8
	inotify@0.11.5
	inout@0.1.4
	inout@0.2.6
	inventory@0.3.25
	io-extras@0.19.0
	io-lifetimes@2.0.4
	io-lifetimes@3.0.1
	ipnet@2.12.2
	is-docker@0.2.0
	is-wsl@0.4.0
	is_terminal_polyfill@1.70.2
	itertools@0.13.0
	itertools@0.15.0
	itoa@1.0.19
	jiff-core@1.1.1
	jiff-static@1.1.1
	jiff@1.1.1
	jni-macros@0.22.4
	jni-sys-macros@0.4.1
	jni-sys@0.3.1
	jni-sys@0.4.1
	jni@0.21.1
	jni@0.22.4
	jobserver@0.1.35
	jpeg-encoder@0.7.1
	js-sys@0.3.107
	jxl-bitstream@1.1.0
	jxl-coding@1.0.1
	jxl-color@0.11.0
	jxl-frame@0.13.3
	jxl-grid@0.6.2
	jxl-image@0.13.0
	jxl-jbr@0.2.1
	jxl-modular@0.11.3
	jxl-oxide-common@1.0.0
	jxl-oxide@0.12.6
	jxl-render@0.12.4
	jxl-threadpool@1.0.0
	jxl-vardct@0.11.1
	keccak@0.2.2
	keyboard-types@0.8.3
	keyring@3.6.3
	khronos-egl@6.0.0
	khronos_api@3.1.0
	kittest@0.5.0
	kqueue-sys@1.1.2
	kqueue@1.2.1
	kurbo@0.11.3
	kurbo@0.13.1
	lazy_static@1.5.1
	leb128fmt@0.1.0
	lebe@0.5.3
	libc@0.2.191
	libdbus-sys@0.2.7
	libloading@0.8.9
	libm@0.2.16
	libmimalloc-sys@0.1.49
	libredox@0.1.25
	libspa-sys@0.10.1
	libspa@0.10.1
	libtest-mimic@0.8.2
	libwayshot-xcap@0.3.3
	linebender_resource_handle@0.1.1
	linux-raw-sys@0.12.1
	linux-raw-sys@0.4.15
	linux-raw-sys@0.9.4
	litemap@0.8.3
	litrs@1.0.1
	lock_api@0.4.14
	log@0.4.35
	lopdf@0.38.0
	lru-slab@0.1.3
	lz4_flex@0.11.6
	maybe-owned@0.3.4
	md-5@0.10.6
	md-5@0.11.0
	memchr@2.8.3
	memmap2@0.9.12
	memoffset@0.9.1
	memory-stats@1.2.0
	mimalloc@0.1.52
	minimal-lexical@0.2.1
	miniz_oxide@0.8.9
	miniz_oxide@0.9.1
	mio@1.2.4
	moxcms@0.8.1
	muda@0.21.2
	multiversion-macros@0.8.1
	multiversion@0.8.1
	multiversion_no_op@1.0.0
	naga-types@30.0.1
	naga@30.0.1
	ndk-context@0.1.1
	ndk-sys@0.6.0+11769913
	ndk@0.9.0
	nix@0.29.0
	nix@0.32.0
	nohash-hasher@0.2.0
	nom@7.1.3
	nom@8.0.0
	nom_locate@5.0.0
	notify-types@2.3.1
	notify@9.0.0
	ntapi@0.4.3
	num-bigint@0.4.8
	num-complex@0.4.6
	num-conv@0.2.2
	num-integer@0.1.47
	num-iter@0.1.46
	num-rational@0.4.2
	num-traits@0.2.19
	num@0.4.3
	num_enum@0.7.6
	num_enum_derive@0.7.6
	objc-sys@0.3.5
	objc2-app-kit@0.2.2
	objc2-app-kit@0.3.2
	objc2-av-foundation@0.3.2
	objc2-avf-audio@0.3.2
	objc2-cloud-kit@0.2.2
	objc2-cloud-kit@0.3.2
	objc2-contacts@0.2.2
	objc2-core-audio-types@0.3.2
	objc2-core-audio@0.3.2
	objc2-core-data@0.2.2
	objc2-core-data@0.3.2
	objc2-core-foundation@0.3.2
	objc2-core-graphics@0.3.2
	objc2-core-image@0.2.2
	objc2-core-image@0.3.2
	objc2-core-location@0.2.2
	objc2-core-media@0.3.2
	objc2-core-services@0.3.2
	objc2-core-text@0.3.2
	objc2-core-video@0.3.2
	objc2-encode@4.1.0
	objc2-foundation@0.2.2
	objc2-foundation@0.3.2
	objc2-image-io@0.3.2
	objc2-io-kit@0.3.2
	objc2-io-surface@0.3.2
	objc2-link-presentation@0.2.2
	objc2-media-toolbox@0.3.2
	objc2-metal@0.2.2
	objc2-metal@0.3.2
	objc2-quartz-core@0.2.2
	objc2-quartz-core@0.3.2
	objc2-symbols@0.2.2
	objc2-ui-kit@0.2.2
	objc2-ui-kit@0.3.2
	objc2-uniform-type-identifiers@0.2.2
	objc2-user-notifications@0.2.2
	objc2@0.5.3
	objc2@0.6.5
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	oorandom@11.1.5
	open@5.4.5
	openssl-probe@0.2.2
	option-ext@0.2.0
	orbclient@0.3.55
	ordered-float@5.5.1
	ordered-stream@0.2.0
	os_pipe@1.2.3
	page_size@0.6.0
	parking@2.2.1
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	parlance@0.1.1
	parley@0.11.1
	parley_data@0.11.1
	pastey@0.2.3
	pdf-writer@0.15.0
	pem-rfc7468@1.0.0
	peniko@0.6.1
	percent-encoding@2.3.2
	petgraph@0.8.3
	phf@0.13.1
	phf@0.14.0
	phf_generator@0.13.1
	phf_generator@0.14.0
	phf_macros@0.13.1
	phf_macros@0.14.0
	phf_shared@0.13.1
	phf_shared@0.14.0
	pic-scale@0.7.12
	pico-args@0.5.0
	pin-project-internal@1.1.13
	pin-project-lite@0.2.17
	pin-project@1.1.13
	piper@0.2.5
	pipewire-sys@0.10.1
	pipewire@0.10.1
	pkcs8@0.11.0
	pkg-config@0.3.34
	plain@0.2.3
	plist@1.10.3
	png@0.17.16
	png@0.18.1
	polling@3.11.0
	pollster@0.4.0
	pollster@1.0.1
	polycool@0.4.0
	portable-atomic-util@0.2.8
	portable-atomic@1.15.0
	postcard@1.1.3
	potential_utf@0.1.6
	powerfmt@0.2.1
	ppv-lite86@0.2.21
	presser@0.3.1
	primal-check@0.3.4
	proc-macro-crate@3.5.0
	proc-macro-error-attr@1.0.4
	proc-macro-error@1.0.4
	proc-macro2@1.0.107
	process-wrap@11.0.0
	profiling@1.0.18
	proptest@1.12.0
	pxfm@0.1.30
	qoi@0.4.1
	quick-error@1.2.3
	quick-error@2.0.1
	quick-xml@0.41.0
	quick-xml@0.42.0
	quinn-proto@0.11.19
	quinn-udp@0.5.16
	quinn@0.11.12
	quote@1.0.47
	r-efi@5.3.0
	r-efi@6.0.0
	rand@0.10.3
	rand@0.8.8
	rand@0.9.5
	rand_chacha@0.3.1
	rand_chacha@0.9.0
	rand_core@0.10.1
	rand_core@0.6.4
	rand_core@0.9.5
	rand_pcg@0.10.3
	rand_xorshift@0.5.0
	range-alloc@0.1.5
	rangemap@1.8.0
	raw-window-handle@0.6.2
	raw-window-metal@1.1.0
	rayon-core@1.13.0
	rayon@1.12.0
	read-fonts@0.39.2
	read-fonts@0.41.0
	read-fonts@0.43.3
	read-fonts@0.44.0
	read-fonts@0.46.0
	redox_syscall@0.4.1
	redox_syscall@0.5.18
	redox_syscall@0.9.5
	redox_users@0.5.3
	ref-cast-impl@1.0.27
	ref-cast@1.0.27
	regex-automata@0.4.18
	regex-syntax@0.8.11
	regex@1.13.1
	renderdoc-sys@1.1.0
	reqwest@0.13.5
	resvg@0.45.1
	resvg@0.48.1
	rfd@0.17.2
	rgb@0.8.53
	ring@0.17.14
	rmcp-macros@3.9.0
	rmcp@3.9.0
	robius-android-env@0.2.0
	robius-common@0.3.0
	robius-share@0.3.0
	roff@1.1.1
	ron@0.12.3
	roxmltree@0.20.0
	roxmltree@0.21.2
	rustc-hash@1.1.0
	rustc-hash@2.1.3
	rustc_version@0.4.1
	rustfft@6.4.1
	rustix-linux-procfs@0.1.1
	rustix@0.38.44
	rustix@1.1.6
	rustls-native-certs@0.8.5
	rustls-pki-types@1.16.0
	rustls-platform-verifier-android@0.2.0
	rustls-platform-verifier@0.7.1
	rustls-webpki@0.103.16
	rustls@0.23.46
	rustversion@1.0.23
	rusty-fork@0.3.1
	ruzstd@0.9.1
	ryu@1.0.23
	same-file@1.0.6
	schannel@0.1.30
	schemars@1.2.3
	schemars_derive@1.2.3
	scoped-tls@1.0.1
	scopeguard@1.2.0
	sctk-adwaita@0.10.1
	secret-service@4.0.0
	security-framework-sys@2.17.0
	security-framework@2.11.1
	security-framework@3.7.0
	self_cell@1.3.0
	semver@1.0.28
	send_wrapper@0.6.0
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_derive_internals@0.30.0
	serde_json@1.0.154
	serde_repr@0.1.21
	serde_spanned@1.1.3
	sha1@0.10.7
	sha2@0.10.9
	sha2@0.11.1
	shake@0.1.0
	shlex@1.3.0
	shlex@2.0.1
	signal-hook-registry@1.4.8
	signature@3.0.0
	simd-adler32@0.3.10
	simd_cesu8@1.2.0
	simdutf8@0.1.5
	simplecss@0.2.2
	siphasher@1.0.4
	skrifa@0.42.1
	skrifa@0.44.0
	skrifa@0.47.0
	skrifa@0.49.0
	slab@0.4.12
	slh-dsa@0.2.0
	slotmap@1.1.1
	smallvec@1.16.5
	smithay-client-toolkit@0.19.2
	smithay-client-toolkit@0.20.0
	smithay-clipboard@0.7.3
	smol_str@0.2.2
	socket2@0.6.5
	spin@0.9.9
	spirv@0.4.0+sdk-1.4.341.0
	spki@0.8.1
	sponge-cursor@0.1.0
	stable_deref_trait@1.2.1
	static_assertions@1.1.0
	strength_reduce@0.2.4
	strict-num@0.1.1
	string-interner@0.19.0
	stringprep@0.1.5
	strsim@0.11.1
	strum@0.28.0
	strum_macros@0.28.0
	subtle@2.6.1
	svgtypes@0.15.3
	svgtypes@0.16.2
	syn@1.0.109
	syn@2.0.119
	syn@3.0.10
	sync_wrapper@1.0.3
	synstructure@0.14.0
	sys-locale@0.3.2
	sysinfo@0.39.6
	sysinfo@0.40.1
	system-configuration-sys@0.6.0
	system-configuration@0.8.0
	system-deps@7.0.8
	tar@0.4.46
	target-features@0.1.6
	target-lexicon@0.13.5
	tempfile@3.27.0
	termcolor@1.4.1
	thiserror-impl@1.0.69
	thiserror-impl@2.0.21
	thiserror@1.0.69
	thiserror@2.0.21
	tiff@0.11.3
	time-core@0.1.9
	time-macros@0.2.32
	time@0.3.55
	tiny-skia-path@0.11.4
	tiny-skia-path@0.12.0
	tiny-skia@0.11.4
	tiny-skia@0.12.0
	tinystr@0.8.5
	tinytemplate@1.2.1
	tinyvec@1.13.3
	tokio-macros@2.7.2
	tokio-rustls@0.26.6
	tokio-stream@0.1.19
	tokio-util@0.7.20
	tokio@1.54.1
	toml@1.1.8+spec-1.1.0
	toml_datetime@1.1.3+spec-1.1.0
	toml_edit@0.25.19+spec-1.1.0
	toml_parser@1.1.5+spec-1.1.0
	toml_writer@1.2.0+spec-1.1.0
	tower-http@0.6.11
	tower-layer@0.3.3
	tower-service@0.3.3
	tower@0.5.3
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing@0.1.44
	transpose@0.2.3
	trash@5.4.0
	tree_magic_mini@3.2.2
	try-lock@0.2.5
	ttf-parser@0.25.1
	twox-hash@2.1.5
	type-map@0.5.1
	typed-path@0.13.0
	typeid@1.0.3
	typenum@1.20.1
	uds_windows@1.2.1
	unarray@0.1.4
	unicode-bidi-mirroring@0.4.0
	unicode-bidi@0.3.18
	unicode-general-category@1.1.0
	unicode-ident@1.0.27
	unicode-linebreak@0.1.5
	unicode-normalization@0.1.26
	unicode-properties@0.1.5
	unicode-script@0.5.9
	unicode-segmentation@1.13.3
	unicode-vo@0.1.0
	unicode-width@0.2.3
	untrusted@0.9.0
	ureq-proto@0.7.1
	ureq@3.5.1
	url@2.5.8
	urlencoding@2.1.3
	usvg@0.45.1
	usvg@0.48.1
	utf16_iter@1.1.0
	utf8-zero@0.8.1
	utf8_iter@1.1.0
	utf8parse@0.2.2
	utf_types@1.0.0
	uuid@1.29.2
	vello_common@0.0.9
	vello_common@0.2.0
	vello_cpu@0.2.0
	verifysign@1.1.2
	version-compare@0.2.1
	version_check@0.9.5
	wait-timeout@0.2.1
	walkdir@2.5.0
	want@0.3.2
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.4+wasi-0.2.12
	wasm-bindgen-futures@0.4.80
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	wasm-encoder@0.263.0
	wasmi@2.0.0
	wasmi_collections@2.0.0
	wasmi_core@2.0.0
	wasmi_ir@2.0.0
	wasmparser@0.228.0
	wasmparser@0.263.0
	wast@263.0.0
	wat@1.263.0
	wayland-backend@0.3.17
	wayland-client@0.31.15
	wayland-csd-frame@0.3.0
	wayland-cursor@0.31.14
	wayland-protocols-experimental@20250721.0.1
	wayland-protocols-misc@0.3.12
	wayland-protocols-wlr@0.3.12
	wayland-protocols@0.32.13
	wayland-scanner@0.31.11
	wayland-server@0.31.14
	wayland-sys@0.31.11
	web-sys@0.3.107
	web-time@1.1.0
	webpki-root-certs@1.0.12
	webpki-roots@1.0.12
	weezl@0.1.12
	wgpu-core-deps-apple@30.0.1
	wgpu-core-deps-emscripten@30.0.1
	wgpu-core-deps-wasm@30.0.1
	wgpu-core-deps-windows-linux-android@30.0.1
	wgpu-core@30.0.1
	wgpu-hal@30.0.1
	wgpu-naga-bridge@30.0.1
	wgpu-types@30.0.1
	wgpu@30.0.1
	widestring@1.2.1
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-collections@0.3.2
	windows-core@0.56.0
	windows-core@0.62.2
	windows-future@0.3.2
	windows-implement@0.56.0
	windows-implement@0.60.2
	windows-interface@0.56.0
	windows-interface@0.59.3
	windows-link@0.2.1
	windows-numerics@0.3.1
	windows-registry@0.6.1
	windows-result@0.1.2
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.45.0
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-sys@0.60.2
	windows-sys@0.61.2
	windows-targets@0.42.2
	windows-targets@0.52.6
	windows-targets@0.53.5
	windows-threading@0.2.1
	windows@0.56.0
	windows@0.62.2
	windows_aarch64_gnullvm@0.42.2
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_gnullvm@0.53.1
	windows_aarch64_msvc@0.42.2
	windows_aarch64_msvc@0.52.6
	windows_aarch64_msvc@0.53.1
	windows_i686_gnu@0.42.2
	windows_i686_gnu@0.52.6
	windows_i686_gnu@0.53.1
	windows_i686_gnullvm@0.52.6
	windows_i686_gnullvm@0.53.1
	windows_i686_msvc@0.42.2
	windows_i686_msvc@0.52.6
	windows_i686_msvc@0.53.1
	windows_x86_64_gnu@0.42.2
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnu@0.53.1
	windows_x86_64_gnullvm@0.42.2
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_gnullvm@0.53.1
	windows_x86_64_msvc@0.42.2
	windows_x86_64_msvc@0.52.6
	windows_x86_64_msvc@0.53.1
	winnow@1.0.5
	winreg@0.55.0
	winresource@0.1.34
	winsafe@0.0.29
	wintab-sys@0.1.0
	wintab@0.1.1
	winx@0.36.4
	wit-bindgen@0.57.1
	wl-clipboard-rs@0.9.4
	write-fonts@0.55.0
	write16@1.0.0
	writeable@0.6.4
	wuff@0.2.10
	x11-dl@2.21.0
	x11rb-protocol@0.13.2
	x11rb@0.13.2
	xcap@0.9.8
	xcb@1.7.1
	xcursor@0.3.11
	xdg-home@1.3.0
	xkbcommon-dl@0.4.2
	xkeysym@0.2.1
	xml-rs@0.8.29
	xml@1.4.0
	xmlwriter@0.1.0
	xxhash-rust@0.8.21
	yeslogic-fontconfig-sys@6.0.1
	yoke-derive@0.8.4
	yoke@0.8.4
	zbus-lockstep-macros@0.5.2
	zbus-lockstep@0.5.2
	zbus@4.4.0
	zbus@5.19.0
	zbus_macros@4.4.0
	zbus_macros@5.19.0
	zbus_names@3.0.0
	zbus_names@4.3.5
	zbus_xml@5.2.1
	zcheapstr@1.2.0
	zerocopy-derive@0.8.63
	zerocopy@0.8.63
	zerofrom-derive@0.1.8
	zerofrom@0.1.8
	zeroize@1.9.1
	zeroize_derive@1.5.0
	zerotrie@0.2.5
	zerovec-derive@0.11.7
	zerovec@0.11.9
	zip@9.9.0
	zlib-rs@0.6.8
	zmij@1.0.23
	zopfli@0.8.4
	zune-core@0.5.3
	zune-inflate@0.2.54
	zune-jpeg@0.5.15
	zune-jpegxl@0.5.2
	zvariant@4.2.0
	zvariant@5.15.1
	zvariant_derive@4.2.0
	zvariant_derive@5.15.1
	zvariant_utils@2.1.0
	zvariant_utils@4.2.0
"

declare -A GIT_CRATES=(
	[craft]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/craft"
	[craft-affinity]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/affinity"
	[craft-agent]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/agent"
	[craft-ai-agents]="https://github.com/storytold/craft-ai-integrations;d94a3593adcff504eaaad9e5aee4c84fd2f07a72;craft-ai-integrations-%commit%/crates/app/ai-agents"
	[craft-appkit]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/appkit"
	[craft-atomic]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/atomic"
	[craft-audio]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/audio"
	[craft-automation]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/automation"
	[craft-behavior]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/behavior"
	[craft-browse]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/browse"
	[craft-cloud-ui]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/cloud-ui"
	[craft-cms]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/cms"
	[craft-codepage]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/codepage"
	[craft-color]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/color"
	[craft-color-transform]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/color-transform"
	[craft-color-ui]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/color-ui"
	[craft-control]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/control"
	[craft-control-protocol]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/control-protocol"
	[craft-crop-geom]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/crop-geom"
	[craft-crs]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/crs"
	[craft-crw]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/crw"
	[craft-dds]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/dds"
	[craft-develop]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/develop"
	[craft-develop-model]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/develop-model"
	[craft-dialogs]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/dialogs"
	[craft-docpath]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/docpath"
	[craft-draw]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/draw"
	[craft-drawingml]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/drawingml"
	[craft-eps]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/eps"
	[craft-file-formats]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/file-formats"
	[craft-flags]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/flags"
	[craft-font-catalog]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/font-catalog"
	[craft-font-info]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/font-info"
	[craft-font-manager]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/font-manager"
	[craft-font-os-fontconfig]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/font-os-fontconfig"
	[craft-font-os-windows]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/font-os-windows"
	[craft-font-store]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/font-store"
	[craft-font-subset]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/font-subset"
	[craft-fonts-build]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/fonts-build"
	[craft-geom]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/geom"
	[craft-heif]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/heif"
	[craft-host]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/host"
	[craft-i18n]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/i18n"
	[craft-idml]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/idml"
	[craft-image-codecs]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/image-codecs"
	[craft-imaging]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/imaging"
	[craft-ipp]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ipp"
	[craft-jpeg]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/jpeg"
	[craft-jsonrpc]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/jsonrpc"
	[craft-keymap]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/keymap"
	[craft-kra]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/kra"
	[craft-layers]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/layers"
	[craft-mcp]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/mcp"
	[craft-media]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/media"
	[craft-menu]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/menu"
	[craft-metadata]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/metadata"
	[craft-metafile]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/metafile"
	[craft-naming]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/naming"
	[craft-nightly]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/nightly"
	[craft-ora]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ora"
	[craft-pages]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/pages"
	[craft-palette]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/palette"
	[craft-pathops]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/pathops"
	[craft-pcraft-bundle]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/pcraft-bundle"
	[craft-pcraft-format]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/pcraft-format"
	[craft-pdf]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/pdf"
	[craft-pdn]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/pdn"
	[craft-platform]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/platform"
	[craft-plist]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/plist"
	[craft-png]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/png"
	[craft-print]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/print"
	[craft-ps]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ps"
	[craft-psd]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/psd"
	[craft-quit]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/quit"
	[craft-raw]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/raw"
	[craft-review]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/review"
	[craft-settings]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/settings"
	[craft-stream-codecs]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/stream-codecs"
	[craft-svg]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/svg"
	[craft-table]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/table"
	[craft-tablet]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/tablet"
	[craft-testkit]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/testkit"
	[craft-text]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/text"
	[craft-texture]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/texture"
	[craft-theme]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/theme"
	[craft-theme-store]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/theme-store"
	[craft-tiff]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/tiff"
	[craft-time]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/time"
	[craft-timeline]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/timeline"
	[craft-tracked]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/tracked"
	[craft-ui]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ui"
	[craft-ui-canvas]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ui-canvas"
	[craft-ui-contract]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ui-contract"
	[craft-ui-macros]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ui-macros"
	[craft-ui-panels]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ui-panels"
	[craft-ui-patterns]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ui-patterns"
	[craft-ui-shell]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ui-shell"
	[craft-ui-widgets]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/ui-widgets"
	[craft-update]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/update"
	[craft-wayland]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/wayland"
	[craft-webp]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/webp"
	[craft-win32]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/win32"
	[craft-window]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/window"
	[craft-winprint-gdi]="https://github.com/storytold/winprint.rs;08c5460c2874b07cb05ac77a593db10803ac6b05;winprint.rs-%commit%/crates/gdi"
	[craft-xcf]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/xcf"
	[craft-xml]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/xml"
	[craft-zip]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/crates/zip"
	[ecolor]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/ecolor"
	[eframe]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/eframe"
	[egui]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/egui"
	[egui-wgpu]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/egui-wgpu"
	[egui-winit]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/egui-winit"
	[egui_extras]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/egui_extras"
	[egui_glow]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/egui_glow"
	[egui_kittest]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/egui_kittest"
	[emath]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/emath"
	[epaint]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/epaint"
	[epaint_default_fonts]="https://github.com/storytold/egui;3825167ffcd80f99c1c72993f084d7cd86c50ba9;egui-%commit%/crates/epaint_default_fonts"
	[harfbuzz-subset-sys]="https://github.com/storytold/harfbuzz;cc507829e86aaddaefaf7087a6399dfe76204e77;harfbuzz-%commit%/rust/harfbuzz-subset-sys"
	[hayro]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/vendor/hayro"
	[hayro-interpret]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/vendor/hayro-interpret"
	[hayro-jbig2]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/vendor/hayro-jbig2"
	[hayro-syntax]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/vendor/hayro-syntax"
	[linesweeper]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/vendor/linesweeper"
	[vello_common]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/vendor/vello_common"
	[vello_cpu]="https://github.com/storytold/craft-libs;0352075f0a8acbd2e88290c6036838079dc6b6ea;craft-libs-%commit%/vendor/vello_cpu"
	[winit]="https://github.com/storytold/winit;60d49bec0ab21a0f085dd0f89587771d42fdeda4;winit-%commit%"
	[winprint]="https://github.com/storytold/winprint.rs;08c5460c2874b07cb05ac77a593db10803ac6b05;winprint.rs-%commit%"
)

RUST_MIN_VER="1.95.0"

inherit cargo desktop shell-completion xdg

MY_PV="${PV/_beta/-ai-beta.}"
MY_PV="${MY_PV//_p/.}"
# Tag commit and date, embedded like the official builds' provenance
# (crates/engine/src/build_info.rs) and used for the AppStream release entry.
PHOTOCRAFT_COMMIT="90c102e4043e651a6e589aaba603e9ad33091fc1"
PHOTOCRAFT_DATE="2026-12-24"
# Build inputs of the official releases that live in their own repositories:
# craft-fonts-ref in .github/workflows/release.yml, and craft-i18n.rev.
CRAFT_FONTS_COMMIT="cc9269cd8d8258785dac603fba3122e5d2556795"
CRAFT_I18N_COMMIT="e56d26244bbac099bfd42e23fb12f78a4be418a7"

DESCRIPTION="PhotoCraft image editor fork with built-in AI editing"
HOMEPAGE="https://github.com/BLEZZ0102/photocraft-ai"
SRC_URI="
	https://github.com/BLEZZ0102/photocraft-ai/archive/refs/tags/v${MY_PV}.tar.gz -> ${P}.tar.gz
	https://github.com/storytold/craft-fonts/archive/${CRAFT_FONTS_COMMIT}.tar.gz
		-> craft-fonts-${CRAFT_FONTS_COMMIT}.gh.tar.gz
	https://github.com/storytold/craft-i18n/archive/${CRAFT_I18N_COMMIT}.tar.gz
		-> craft-i18n-${CRAFT_I18N_COMMIT}.gh.tar.gz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/${PN}-${MY_PV}"

# PhotoCraft code, app icon and the interface translations are MIT OR
# Apache-2.0. Embedded assets: Inter, JetBrains Mono and the craft-fonts faces
# (OFL-1.1), Lucide/Feather icons (ISC, MIT), the SCOWL word list
# (myspell-en_CA-KevinAtkinson), the German Morphy word list (CC-BY-SA-4.0)
# and libfacedetection weights (BSD). The ArtCraft brand artwork under
# docs/brand is not installed.
LICENSE="
	|| ( Apache-2.0 MIT )
	BSD CC-BY-SA-4.0 ISC MIT OFL-1.1 myspell-en_CA-KevinAtkinson
"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD Boost-1.0 CC0-1.0
	CDLA-Permissive-2.0 IJG ISC MIT MPL-2.0 Old-MIT UbuntuFontLicense-1.0
	UoI-NCSA Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+heif"
# The upstream suite has thousands of tests, many of which need a GPU.
RESTRICT="test"

BDEPEND="
	virtual/pkgconfig
"
# winit, wgpu, xkbcommon and craft-libs load these with dlopen() at runtime
# (packaging/linux/nfpm.yaml), so they are not ELF NEEDED entries.
RDEPEND="
	dev-libs/wayland
	media-libs/fontconfig
	|| (
		media-libs/vulkan-loader
		media-libs/libglvnd
	)
	sys-apps/dbus
	sys-apps/xdg-desktop-portal
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXcursor
	x11-libs/libXi
	x11-libs/libxkbcommon[X]
"

# Upstream's release profile strips both binaries.
QA_PRESTRIPPED="usr/bin/photocraft usr/bin/photocraft-cli"

src_prepare() {
	default

	# Upstream pins its egui, winit and craft-libs (krilla, hayro*, linesweeper,
	# vello_*) forks through [patch.crates-io] git entries. Cargo resolves patch
	# sources directly, so the [patch] tables cargo.eclass generates for
	# GIT_CRATES cannot redirect them offline; point them at the unpacked
	# tarballs instead. This also covers the unused egui_demo_lib,
	# egui_inspection and egui_system_font_provider patches, which pycargoebuild
	# leaves out of GIT_CRATES.
	local craft_commit egui_commit winit_commit
	IFS=';' read -r _ craft_commit _ <<< "${GIT_CRATES[craft-ui]}"
	IFS=';' read -r _ egui_commit _ <<< "${GIT_CRATES[egui]}"
	IFS=';' read -r _ winit_commit _ <<< "${GIT_CRATES[winit]}"
	local craft_git="git = \"https://github.com/storytold/craft-libs\", rev = \"${craft_commit}\""
	local egui_git="git = \"https://github.com/storytold/egui.git\", rev = \"${egui_commit}\""
	local winit_git="git = \"https://github.com/storytold/winit.git\", rev = \"${winit_commit}\""
	sed -i \
		-e "/^\[patch\.crates-io\]/,/^\[/{
			s|^\([a-z0-9_-]*\) = { ${craft_git} }|\1 = { path = \"${WORKDIR}/craft-libs-${craft_commit}/vendor/\1\" }|
			s|^\([a-z_-]*\) = { ${egui_git} }|\1 = { path = \"${WORKDIR}/egui-${egui_commit}/crates/\1\" }|
			s|^winit = { ${winit_git} }|winit = { path = \"${WORKDIR}/winit-${winit_commit}\" }|
		}" \
		Cargo.toml || die
	if sed -n '/^\[patch\.crates-io\]/,/^\[/p' Cargo.toml | grep -q 'git = '; then
		die "Unhandled git entries in [patch.crates-io]"
	fi

	# A bump that forgets this pin would embed translations from another
	# revision.
	[[ $(< craft-i18n.rev) == "${CRAFT_I18N_COMMIT}" ]] ||
		die "CRAFT_I18N_COMMIT does not match craft-i18n.rev"
}

src_configure() {
	# Without these, PhotoCraft builds with an English-only interface and leaves
	# CJK, Arabic, Hebrew, Thai and other scripts to the installed fonts.
	# *_REQUIRED turns missing data into a build failure, as in the releases.
	export CRAFT_FONTS_DIR="${WORKDIR}/craft-fonts-${CRAFT_FONTS_COMMIT}"
	export CRAFT_FONTS_REQUIRED=1
	export CRAFT_I18N_DIR="${WORKDIR}/craft-i18n-${CRAFT_I18N_COMMIT}"
	export CRAFT_I18N_REQUIRED=1

	# No --locked: the GIT_CRATES support in cargo.eclass overrides the egui,
	# winit, craft-libs and winprint git dependencies through [patch]
	# sections, which is a resolution change, so cargo has to rewrite
	# Cargo.lock. The generated config sets net.offline, so the rewrite still
	# happens without network access.
	cargo_src_configure
}

src_compile() {
	export PHOTOCRAFT_BUILD_SHA="${PHOTOCRAFT_COMMIT}"
	export PHOTOCRAFT_BUILD_DATE="${PHOTOCRAFT_DATE}"

	cargo_src_compile -p photocraft -p photocraft-cli --bins \
		$(usev heif "--features heif")
	# Upstream builds this example in its own cargo run so its
	# dev-dependencies' features are not unified into the binaries.
	cargo_src_compile -p photocraft-cli --example man-and-completions \
		$(usev heif "--features heif")

	"$(cargo_target_dir)"/examples/man-and-completions "${T}"/cli-docs || die
}

src_install() {
	dobin "$(cargo_target_dir)"/{photocraft,photocraft-cli}

	doman "${T}"/cli-docs/*.1
	newbashcomp "${T}"/cli-docs/photocraft-cli.bash photocraft-cli
	newzshcomp "${T}"/cli-docs/_photocraft-cli _photocraft-cli
	newfishcomp "${T}"/cli-docs/photocraft-cli.fish photocraft-cli.fish

	local app_id=ai.storyteller.photocraft
	domenu packaging/linux/${app_id}.desktop
	insinto /usr/share/mime/packages
	newins packaging/linux/${app_id}.mime.xml ${app_id}.xml
	# Send bug reports for this fork to the fork, not to official PhotoCraft.
	sed -e "s/@VERSION@/${MY_PV}/g" -e "s/@DATE@/${PHOTOCRAFT_DATE}/g" \
		-e "s|https://github.com/storytold/photocraft/issues|${HOMEPAGE}/issues|" \
		packaging/linux/${app_id}.metainfo.xml.in > "${T}"/${app_id}.metainfo.xml || die
	insinto /usr/share/metainfo
	doins "${T}"/${app_id}.metainfo.xml
	insinto /usr/share/icons
	doins -r assets/app-icon/hicolor

	dodoc README.md NOTICE ATTRIBUTION.md assets/dict/LICENSE-DE-MORPHY.txt
	# Licences of the craft-fonts faces, named as in the official packages.
	local ofl family
	for ofl in "${CRAFT_FONTS_DIR}"/fonts/*/OFL.txt; do
		family=${ofl%/OFL.txt}
		newdoc "${ofl}" "OFL-${family##*/}.txt"
	done
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "This is an unofficial community fork of PhotoCraft; it installs the"
	elog "same 'photocraft' command and desktop ID as upstream PhotoCraft."
	elog
	elog "ChatGPT-subscription AI editing runs through the Codex CLI, found via"
	elog "PATH or PHOTOCRAFT_CODEX_PATH. Upstream only validates it on Windows."
	elog "Gemini, FLUX and Seedream editing use your own API keys instead, which"
	elog "are stored through the Secret Service API (KWallet or GNOME Keyring)."
	elog "Generation sends the image and prompt to the selected online service."
}
