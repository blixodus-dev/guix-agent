(define-module (agent packages python-xyz)
  #:use-module (guix build-system pyproject)
  #:use-module (guix download)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (gnu packages build-tools)
  #:use-module (gnu packages check)
  #:use-module (gnu packages libffi)
  #:use-module (gnu packages protobuf)
  #:use-module (gnu packages python-build)
  #:use-module (gnu packages python-check)
  #:use-module (gnu packages python-web)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages time))

(define-public python-uv-dynamic-versioning
  (package
    (name "python-uv-dynamic-versioning")
    (version "0.14.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/ninoseki/uv-dynamic-versioning/")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0zb13ylzi6cp4dyv54xahbjh6sadm57fbnzbh6y27fhr1vsf85z2"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-dunamai python-hatchling python-jinja2
                             python-tomlkit))
    (native-inputs (list python-hatchling))
    (home-page "https://github.com/ninoseki/uv-dynamic-versioning/")
    (synopsis "Dynamic versioning based on VCS tags for uv/hatch project")
    (description "Dynamic versioning based on VCS tags for uv/hatch project.")
    (license license:expat)))

(define-public python-jsonpath
  (package
    (name "python-jsonpath")
    (version "1.1.5")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/sean2077/jsonpath-python")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "1ydgnhij15dwsxjv90rbmy9m17h6qpx5vfh0i9nhrxk85kg0d2yf"))))
    (build-system pyproject-build-system)
    (native-inputs (list python-hatchling python-pytest
                         python-pytest-benchmark))
    (home-page "https://github.com/sean2077/jsonpath-python")
    (synopsis "A lightweight and powerful JSONPath implementation for Python")
    (description
     "This package provides a lightweight and powerful JSONPath implementation for
Python.")
    (license #f)))

(define-public python-rfc8785
  (package
    (name "python-rfc8785")
    (version "0.1.4")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "rfc8785" version))
       (sha256
        (base32 "1nmlvs0mcwx9dk06smpcnh90q4238c1yfi1vd97yw3py549q8ig5"))))
    (build-system pyproject-build-system)
    (native-inputs (list python-flit-core python-pytest))
    (home-page "https://pypi.org/project/rfc8785")
    (synopsis
     "A pure-Python implementation of RFC 8785 (JSON Canonicalization Scheme)")
    (description
     "This package provides a pure-Python implementation of RFC 8785 (JSON
Canonicalization Scheme).")
    (license #f)))

(define-public python-miniaudio
  (package
    (name "python-miniaudio")
    (version "1.73")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/irmen/pyminiaudio")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "04x3qsrmhq4416gxy57cac6y792s560p2x0r1f3v5njn988zmsw5"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-cffi))
    (native-inputs (list python-cffi python-setuptools))
    (home-page "https://github.com/irmen/pyminiaudio")
    (synopsis
     "python bindings for the miniaudio library and its decoders (mp3, flac, ogg vorbis, wav)")
    (description
     "python bindings for the miniaudio library and its decoders (mp3, flac, ogg
vorbis, wav).")
    (license #f)))

(define-public python-tree-sitter-bash
  (package
    (name "python-tree-sitter-bash")
    (version "0.25.1")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/tree-sitter/tree-sitter-bash")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0qglzigcy2sizpvpd3qik9lnnmh85dkhz5jl2aiias9p74p3bm1q"))))
    (build-system pyproject-build-system)
    (native-inputs (list python-setuptools))
    (home-page "https://github.com/tree-sitter/tree-sitter-bash")
    (synopsis "Bash grammar for tree-sitter")
    (description "Bash grammar for tree-sitter.")
    (license license:expat)))

(define-public python-uuid-utils
  (package
    (name "python-uuid-utils")
    (version "1.2.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/aminalaee/uuid-utils")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0gaa9npc77y8izd5jqlp8hx0rx8c1463qkcwh2dxdmccmfaw99h3"))))
    (build-system pyproject-build-system)
    (native-inputs (list maturin))
    (home-page "https://github.com/aminalaee/uuid-utils")
    (synopsis
     "Fast, drop-in replacement for Python's uuid module, powered by Rust.")
    (description
     "Fast, drop-in replacement for Python's uuid module, powered by Rust.")
    (license #f)))

(define-public python-agent-client-protocol
  (package
    (name "python-agent-client-protocol")
    (version "1.0.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "agent_client_protocol" version))
       (sha256
        (base32 "09a4fnxv6fgdbp07qyg28cvvha0hrb8844qr664v1vmajsclv494"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-pydantic python-pydantic-core))
    (native-inputs (list python-pdm-backend))
    (home-page "https://agentclientprotocol.github.io/python-sdk/")
    (synopsis
     "A Python implement of Agent Client Protocol (ACP, by Zed Industries)")
    (description
     "This package provides a Python implement of Agent Client Protocol (ACP, by Zed
Industries).")
    (license #f)))

(define-public python-mcp-types
  (package
    (name "python-mcp-types")
    (version "2.3.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "mcp_types" version))
       (sha256
        (base32 "0qn33xw88p9zm3fr5smpk9c7xpdds7kcw3wljjdf2pmkxm4nbr6i"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-pydantic python-typing-extensions))
    (native-inputs (list python-hatchling python-uv-dynamic-versioning))
    (home-page "https://modelcontextprotocol.io")
    (synopsis "Model Context Protocol wire types")
    (description "Model Context Protocol wire types.")
    (license license:expat)))

(define-public python-opentelemetry-proto
  (package
    (name "python-opentelemetry-proto")
    (version "1.45.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "opentelemetry_proto" version))
       (sha256
        (base32 "0z57kjr5l4mas6ayh271ndwmgmr4jam3i4j3d6j92rk1wjazpq3r"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-protobuf-6))
    (native-inputs (list python-hatchling))
    (home-page
     "https://github.com/open-telemetry/opentelemetry-python/tree/main/opentelemetry-proto")
    (synopsis "OpenTelemetry Python Proto")
    (description "@code{OpenTelemetry} Python Proto.")
    (license #f)))

(define-public python-opentelemetry-exporter-http-transport
  (package
    (name "python-opentelemetry-exporter-http-transport")
    (version "0.66b1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "opentelemetry_exporter_http_transport" version))
       (sha256
        (base32 "0lkrisggw5hzdyp3k98smcz86q8wjpl03n9a1g78c9gm7ch80c24"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-opentelemetry-api))
    (native-inputs (list python-hatchling))
    (home-page
     "https://github.com/open-telemetry/opentelemetry-python/tree/main/exporter/opentelemetry-exporter-http-transport")
    (synopsis "OpenTelemetry Exporters HTTP transport")
    (description "@code{OpenTelemetry} Exporters HTTP transport.")
    (license #f)))

(define-public python-opentelemetry-exporter-otlp-common
  (package
    (name "python-opentelemetry-exporter-otlp-common")
    (version "0.66b1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "opentelemetry_exporter_otlp_common" version))
       (sha256
        (base32 "1y93kq717qjivymfzg1n3kkhqqzqzm35bza5xcgsr191g940653b"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-opentelemetry-sdk))
    (native-inputs (list python-hatchling))
    (home-page
     "https://github.com/open-telemetry/opentelemetry-python/tree/main/exporter/opentelemetry-exporter-otlp-common")
    (synopsis "OpenTelemetry OTLP HTTP export utilities")
    (description "@code{OpenTelemetry} OTLP HTTP export utilities.")
    (license #f)))

(define-public python-opentelemetry-exporter-otlp-proto-common
  (package
    (name "python-opentelemetry-exporter-otlp-proto-common")
    (version "1.45.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "opentelemetry_exporter_otlp_proto_common" version))
       (sha256
        (base32 "1xi80r52p1c9lcflk8qab6klr5v4xzq195f49y05gkvvlv1xqjif"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-opentelemetry-proto))
    (native-inputs (list python-hatchling))
    (home-page
     "https://github.com/open-telemetry/opentelemetry-python/tree/main/exporter/opentelemetry-exporter-otlp-proto-common")
    (synopsis "OpenTelemetry Protobuf encoding")
    (description "@code{OpenTelemetry} Protobuf encoding.")
    (license #f)))

(define-public python-opentelemetry-exporter-otlp-proto-http
  (package
    (name "python-opentelemetry-exporter-otlp-proto-http")
    (version "1.45.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "opentelemetry_exporter_otlp_proto_http" version))
       (sha256
        (base32 "1dvz55f8wb4ib9f0cqbd4206i3wspxs1hjwjjsaqgzg3bi01ihj5"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-googleapis-common-protos
                             python-opentelemetry-api
                             python-opentelemetry-exporter-http-transport
                             python-opentelemetry-exporter-otlp-common
                             python-opentelemetry-exporter-otlp-proto-common
                             python-opentelemetry-proto
                             python-opentelemetry-sdk
                             python-requests
                             python-typing-extensions))
    (native-inputs (list python-hatchling))
    (home-page
     "https://github.com/open-telemetry/opentelemetry-python/tree/main/exporter/opentelemetry-exporter-otlp-proto-http")
    (synopsis "OpenTelemetry Collector Protobuf over HTTP Exporter")
    (description "@code{OpenTelemetry} Collector Protobuf over HTTP Exporter.")
    (license #f)))

(define-public python-mistralai
  (package
    (name "python-mistralai")
    (version "3.5.0")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "mistralai" version))
       (sha256
        (base32 "1i3v16xkg7pbfi23m60qa58j295aia2c3zb7jh0ag2cbvi0d4hs5"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-eval-type-backport
                             python-httpx2
                             python-jsonpath
                             python-opentelemetry-api
                             python-opentelemetry-semantic-conventions
                             python-pydantic
                             python-dateutil
                             python-typing-inspection))
    (native-inputs (list python-hatchling))
    (home-page #f)
    (synopsis "Python Client SDK for the Mistral AI API.")
    (description "Python Client SDK for the Mistral AI API.")
    (license #f)))

(define-public python-mistralai-otel-observability
  (package
    (name "python-mistralai-otel-observability")
    (version "0.6.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "mistralai_otel_observability" version))
       (sha256
        (base32 "0h2ich6z6m3cs6rxdhnm01jwr7dblwy4bww67a4jqvdc0xz50ghv"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-opentelemetry-api
                             python-opentelemetry-exporter-otlp-proto-http
                             python-opentelemetry-sdk))
    (native-inputs (list python-hatchling python-uv-dynamic-versioning))
    (home-page "https://mistral.ai")
    (synopsis "OTLP-first Mistral AI observability SDK")
    (description "OTLP-first Mistral AI observability SDK.")
    (license #f)))

(define-public python-mistralai-vibe-harness
  (package
    (name "python-mistralai-vibe-harness")
    (version "0.1.49")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "mistralai_vibe_harness" version))
       (sha256
        (base32 "0kcj11538nah3ha7kvqrfkmlxmifh9qnv2fn226x8f92kn70w89b"))))
    (build-system pyproject-build-system)
    (propagated-inputs (list python-httpx
                             python-jsonpatch
                             python-mcp
                             python-mistralai
                             python-pydantic
                             python-pyyaml
                             python-structlog
                             python-tenacity))
    (native-inputs (list maturin))
    (home-page #f)
    (synopsis "Mistral Vibe Harness runtime & bindings")
    (description "Mistral Vibe Harness runtime & bindings.")
    (license #f)))
