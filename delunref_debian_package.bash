#! /bin/bash
################################################################################
#
#   Clean up unreferenced packages from RPiRepo repository using reprepro
#
#   16 February, 2026 - E M Thornber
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
    echo "Usage: $0 [-h] [-U <github user>]" >&2
    echo "Version: $VERSION" >&2
    echo "This script removes unreferenced packages from the TRIXIE apt repository" >&2
    echo >&2
    echo "Options:" >&2
    echo "  -h    Display this help message" >&2
    echo "  -U    Specify Github User (default: emthornber)" >&2
}

# Initialize variables
OPTIONS="-V"
REPREPRO=/usr/bin/reprepro
REPO_BASEDIR="/mnt/RPiSSD1/repository/rpi13repo/raspbian"
USER="emthornber"

# Parse command line options
while getopts ":hU:" opt; do
    case ${opt} in
    h )
        help
        exit 0
        ;;
    U )
        USER=$OPTARG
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

$REPREPRO $OPTIONS --basedir $REPO_BASEDIR deleteunreferenced
