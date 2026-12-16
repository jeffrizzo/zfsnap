#!/bin/sh
# This file is licensed under the BSD-3-Clause license.
# See the AUTHORS and LICENSE files for more information.

. ../spec_helper.sh
. ../../share/zfsnap/core.sh

# Nothing excluded: all datasets are included and it returns 1
LIST='zpool	-
zpool/child	true
zpool/child/grandchild	-'
ItsRetvalIs "FilterAutoSnapshot \"$LIST\"" 'zpool zpool/child zpool/child/grandchild' 1
ItReturns "FilterAutoSnapshot \"$LIST\"; [ \"$AUTOSNAP_EXCLUDED\" = '' ]" 0

# Excluded descendant: returns 0 and lists only the remaining datasets
LIST='zpool	-
zpool/child	false
zpool/child/grandchild	false
zpool/other	-'
ItsRetvalIs "FilterAutoSnapshot \"$LIST\"" 'zpool zpool/other' 0
ItReturns "FilterAutoSnapshot \"$LIST\"; [ \"$AUTOSNAP_EXCLUDED\" = 'zpool/child zpool/child/grandchild' ]" 0

# A local "true" under an excluded parent is included again
LIST='zpool	false
zpool/child	true'
ItsRetvalIs "FilterAutoSnapshot \"$LIST\"" 'zpool/child' 0

# Case-insensitive "false"
LIST='zpool	FALSE'
ItsRetvalIs "FilterAutoSnapshot \"$LIST\"" '' 0

# Values other than "false" do not exclude
LIST='zpool	no
zpool/child	falsey'
ItsRetvalIs "FilterAutoSnapshot \"$LIST\"" 'zpool zpool/child' 1

# Empty input
ItsRetvalIs "FilterAutoSnapshot ''" '' 1

ExitTests
