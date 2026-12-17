{ pkgs, ... }:
let
  # API_Fuzzer Setup
  APIFuzzer = pkgs.python3.withPackages (ps: with ps; [ requests colorama ]);

  APIFuzzerSrc = pkgs.fetchFromGitHub {
    owner = "PandaSt0rm";
    repo = "webfuzz_api";
    rev = "a8effc7d7a0ba7ad1822e17770e016fc533c81f9";
    hash = "sha256-xiH7kbVAXhTZzEZD92WHbmZ9P6eH0KjH/iXfrwIyXBk=";
  };
  
  # FinalRecon Setup
  FinalRecon = pkgs.python3.withPackages (ps: with ps; [
    aiodns
    aiohttp
    beautifulsoup4
    dnslib
    lxml
    psycopg2
    requests
    tldextract
    packaging
  ]);

  FinalReconSrc = pkgs.fetchFromGitHub {
    owner = "thewhiteh4t";
    repo = "FinalRecon";
    rev = "v1.1.6";
    hash = "sha256-D2cbRljBHSnACAy6tDkFXexxsh4zu2Lm/S1IzG8AhB4=";
  };
  
  # ReconSpider Setup
  ReconSpider = pkgs.python3.withPackages (ps: [ ps.scrapy ]);

  reconspider = pkgs.fetchzip {
    url = "https://cdn.services-k8s.prod.aws.htb.systems/content/modules/144/ReconSpider.v1.2.zip";
    hash = "sha256-mGZ8YhWV55cqZHVDpCNQdT4K01TNB//GPDICPv06b5o=";
    stripRoot = false;    # Don't change the zips structure (For organization)
    extension = "zip";
  };

  # Wenum Setup (Needs Python 3.12 SMH My Head)
  py = pkgs.python312Packages;

  wenum = py.buildPythonApplication {
    pname = "wenum";
    version = "0.1.0";
    pyproject = true;
    src = wenumSrc;
    postPatch = ''
      substituteInPlace src/wenum/helpers/file_func.py \
        --replace-fail "import pkg_resources" "import importlib.resources" \
        --replace-fail 'pkg_resources.resource_filename("wenum", FILTER_HELP_FILE)' 'str(importlib.resources.files("wenum") / FILTER_HELP_FILE)'
    '';
    build-system = [ py.poetry-core ];
    dependencies = (with py; [
      beautifulsoup4 chardet pycurl pyparsing pysocks python-dateutil
      pytz requests rich six tomlkit
    ]) ++ [ linkfinder ];
    pythonRelaxDeps = true;
    pythonRemoveDeps = [ "linkfinder" ];
    doCheck = false;
  };
  
  wenumSrc = pkgs.fetchFromGitHub {
    owner = "WebFuzzForge";
    repo = "wenum";
    rev = "6cbb2d7b15faa24ae83402529b4f57f78ec51867";
    fetchSubmodules = true;   # pulls in src/linkfinder
    hash = "sha256-nYewUwDWmR9WTC6uJ7yhNQZke8OWBxNYe3OlNprGgno=";
  };

  linkfinder = py.buildPythonPackage {
    pname = "linkfinder";
    version = "unstable";
    format = "setuptools";
    src = "${wenumSrc}/src/linkfinder";
    dependencies = [ py.jsbeautifier ];
    doCheck = false;
  };
in
{
/* ███████████                     █████                                         
  ░░███░░░░░███                   ░░███                                          
   ░███    ░███  ██████    ██████  ░███ █████  ██████    ███████  ██████   █████ 
   ░██████████  ░░░░░███  ███░░███ ░███░░███  ░░░░░███  ███░░███ ███░░███ ███░░  
   ░███░░░░░░    ███████ ░███ ░░░  ░██████░    ███████ ░███ ░███░███████ ░░█████ 
   ░███         ███░░███ ░███  ███ ░███░░███  ███░░███ ░███ ░███░███░░░   ░░░░███
   █████       ░░████████░░██████  ████ █████░░████████░░███████░░██████  ██████ 
  ░░░░░         ░░░░░░░░  ░░░░░░  ░░░░ ░░░░░  ░░░░░░░░  ░░░░░███ ░░░░░░  ░░░░░░  
                                                        ███ ░███                 
                                                       ░░██████                  
                                                        ░░░░░░                   */
  home.packages = with pkgs; [
    burpsuite
    dig
    dnsenum
    feroxbuster
    ffuf
    firefox                # For ZAP (command -v ...) and remember to add
    geckodriver            # it in Tools>Selenium
    gobuster
    metasploit
    nikto
    nmap
    seclists
    wenum
    wget
    whatweb
    whois
    xsstrike
    zap

    # Setup for API Fuzzer. Wrapper so I can call apifuzzer in my shell.
    (pkgs.writeShellScriptBin "apifuzzer" ''
      exec ${APIFuzzer}/bin/python ${APIFuzzerSrc}/api_fuzzer.py "$@"
    '')

    # Setup for FinalRecon. Creates a wrapper I can use to call 
    # "finalrecon" in my shell.
    (pkgs.writeShellScriptBin "finalrecon" ''
      exec ${FinalRecon}/bin/python ${FinalReconSrc}/finalrecon.py "$@"
    '')
    
    # Setup for ReconSpider. Installs scrapy & adds this wrapper underneath
    # to create an alias so I can call "reconspider" in my shell.
    (pkgs.writeShellScriptBin "reconspider" ''
      exec ${ReconSpider}/bin/python ${reconspider}/ReconSpider.py "$@"
    '')
  ];

/*   █████████            █████                        
    ███░░░░░███          ░░███                         
   ░███    ░░░   ██████  ███████   █████ ████ ████████ 
   ░░█████████  ███░░███░░░███░   ░░███ ░███ ░░███░░███
    ░░░░░░░░███░███████   ░███     ░███ ░███  ░███ ░███
    ███    ░███░███░░░    ░███ ███ ░███ ░███  ░███ ░███
   ░░█████████ ░░██████   ░░█████  ░░████████ ░███████ 
    ░░░░░░░░░   ░░░░░░     ░░░░░    ░░░░░░░░  ░███░░░  
                                              ░███     
                                              █████    
                                              ░░░░░     */
home.file = {
  "Wordlists/seclists".source = "${pkgs.seclists}/share/wordlists/seclists";
  };
}
