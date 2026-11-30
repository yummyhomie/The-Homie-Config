{ pkgs, ... }:
let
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
    ffuf
    firefox                # For ZAP (command -v ...) and remember to add
    geckodriver            # it in Tools>Selenium
    gobuster
    metasploit
    nikto
    nmap
    seclists
    wget
    whatweb
    whois
    zap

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
