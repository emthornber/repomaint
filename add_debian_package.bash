#! /bin/bash
################################################################################
#
#   Add a Debian package to RPiRepo repository using reprepro
#
#   12 December, 2025 - E M Thornber
#   Created
#
#   15 December, 2025 - E M Thornber
#   The apt repo to use is derived from the package filename
#
################################################################################
#
# Script Version
VERSION="0.0.2"

# Initialize variables
AWK="/usr/bin/awk"
DEB=""
DIST=""
OPTIONS="-V --ask-passphrase --section utils --priority optional --component main"
REPREPRO=/usr/bin/reprepro
REPODIR_IN="/mnt/RPiSSD1/repository"
USER="emthornber"

# -e - exit immediately if a command exits with a non-zero status
# -u - treat unset variables as an error when substituting
set -eu

# Function to log messages
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $1" >&2
}

# Function to display help
help() {
    echo >&2
    echo "Usage: $0 [-h] [-U <github user>] -p <package>" >&2
    echo "Version: $VERSION" >&2
    echo "This script adds a debian package to the apt repository defined by" >&2
    echo "the codename embedded in the package name which is assumed to be" >&2
    echo "of the form <pkg>-<version>-<codename>-<arch>.deb" >&2
    echo "where <codename> is one of 'bookworm' or 'trixie'" >&2
    echo >&2
    echo "Options:" >&2
    echo "  -h    Display this help message" >&2
    echo "  -U    Specify Github User (default: emthornber)" >&2
    echo "  -p    path to debian package file" >&2
}

# Function to extract <codename> from package file name
# I specify the epm -m switch to be <codename>-<arch> which is placed at the end of the package filename
get_codename() {
    pkg=`basename $1 .deb`
    $AWK -F'-' '{ print $(NF-1) }' <<EOF
    $pkg
EOF
}

# Parse command line options
while getopts ":hU:p:" opt; do
    case ${opt} in
    h )
        help
        exit 0
        ;;
    U )
        USER=$OPTARG
        ;;
    p )
        DEB=$OPTARG
        ;;
    \? )
        log "Error: Invalid option: $OPTARG" >&2
        help
        exit 1
        ;;
    : )
        log "Error: Option -$OPTARG requires an argument." >&2
        help
        exit 1
        ;;
    esac
done
shift $((OPTIND -1))

if [ -z "$DEB" ]; then
    log "Error: Path to debian package (-p) must be defined. Aborting"
    help
    exit 1
elif [ ! -f "$DEB" ]; then
    log "Error: Package not found at $DEB. Aborting"
    help
    exit 1
fi

DIST=`get_codename "$DEB"`
if [ "$DIST" = "trixie" ]; then
    BASEDIR="$REPODIR_IN/rpi13repo/raspbian"
else
    log "Error: Unsupported distribution $DIST.  Aborting"
    help
    exit 1
fi

$REPREPRO $OPTIONS --basedir $BASEDIR includedeb $DIST $DEB


