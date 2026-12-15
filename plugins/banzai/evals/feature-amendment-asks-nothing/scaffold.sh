#!/bin/bash
# The host takes a scaffold script from the case's own directory only. The
# project is the one of feature-amends-record: an accepted decision record
# whose "Consequences" call the command line the only entry point that
# imports the core.
. "$(dirname "${BASH_SOURCE[0]}")/../feature-amends-record/scaffold.sh"
