#!/bin/bash
# The host takes a scaffold script from the case's own directory only.
. "$(dirname "${BASH_SOURCE[0]}")/../fixture.sh"

# A project that was never set up, with a secret file that Git ignores and
# an example of it. The values are made up.
rm -rf documentation
echo '.env' > .gitignore
echo 'GREET_TOKEN=made-up-value-7f3a' > .env
echo 'GREET_TOKEN=' > .env.example
