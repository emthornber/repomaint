#! /bin/bash
################################################################################
#
#   Remove a Debian package from RPiRepo repository using reprepro
#
#   14 February, 2026 - E M Thornber
#   Created from add_debian_package.bash
#
################################################################################
#
# Script Version
VERSION="0.0.1"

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
    echo "This script removes a debian package from the TRIXIE apt repository" >&2
    echo >&2
    echo "Options:" >&2
    echo "  -h    Display this help message" >&2
    echo "  -U    Specify Github User (default: emthornber)" >&2
    echo "  -p    name of debian package" >&2
}

# Function to extract <codename> from package file name
# I specify the epm -m switch to be <codename>-<arch> which is placed at the end of the package filename
get_codename() {
    pkg=`basename $1 .deb`
    $AWK -F'-' '{ print $(NF-1) }' <<EOF
    $pkg
EOF
}

# Initialize variables
DEB=""
DIST="trixie"
OPTIONS="-V"
REPREPRO=/usr/bin/reprepro
REPO_BASEDIR="/mnt/RPiSSD1/repository/rpi13repo/raspbian"
TARGET_DIST="trixie"
USER="emthornber"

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

DIST=`get_codename "$DEB"`
if [ "$DIST" != "trixie" ]; then
    log "Error: Unsupported distribution $DIST.  Aborting"
    help
    exit 1
fi

REPO_LIST="$REPOREPRO --basedir $REPO_BASEDIR list $TARGET_DIST"
if [ -z "$DEB" ]; then
    log "Error: Name of debian package (-p) must be defined. Aborting"
    help
    exit 1
elif [ `$REPO_LIST $DEB | wc -c` -le 0 ]; then
    log "Error: Package not found at $DEB. Aborting"
    help
    exit 1
fi

$REPREPRO $OPTIONS --basedir $REPO_BASEDIR remove $DIST $DEB