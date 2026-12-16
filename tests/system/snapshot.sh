#!/bin/sh
# This file is licensed under the BSD-3-Clause license.
# See the AUTHORS and LICENSE files for more information.

. ../spec_helper.sh

zfsnap='../../sbin/zfsnap.sh'
zfs=`which zfs`

DATASET="$TEST_POOL/$TEST_DATASET"

TEST_DATE="2020-01-01_10.00.00"

echo ""
echo "Snapshot without any options"
VerifySnapNotExists "$DATASET@$TEST_DATE--1m"
ItReturns "CURRENT_DATE=$TEST_DATE $zfsnap snapshot $DATASET 2> /dev/null" 0
for subds in $TEST_SUBDATASETS
do
	VerifySnapNotExists "$DATASET/$subds@$TEST_DATE--1m"
done
DestroySnap "$DATASET@$TEST_DATE--1m"

echo ""
echo "Prefixed snapshot (-p)"
VerifySnapNotExists "$DATASET@zs-$TEST_DATE--1m"
ItReturns "CURRENT_DATE=$TEST_DATE $zfsnap snapshot -p zs $DATASET 2> /dev/null" 0
for subds in $TEST_SUBDATASETS
do
	VerifySnapNotExists "$DATASET/$subds@zs-$TEST_DATE--1m"
done
DestroySnap "$DATASET@zs-$TEST_DATE--1m"

echo ""
echo "Snapshot with 1y TTL (-a)"
VerifySnapNotExists "$DATASET@$TEST_DATE--1y"
ItReturns "CURRENT_DATE=$TEST_DATE $zfsnap snapshot -a 1y $DATASET 2> /dev/null" 0
for subds in $TEST_SUBDATASETS
do
	VerifySnapNotExists "$DATASET/$subds@$TEST_DATE--1y"
done
DestroySnap "$DATASET@$TEST_DATE--1y"

TEST_DATE="2020-02-01_10.00.00"

echo ""
echo "Recursive snapshot (-r)"
VerifySnapNotExists "$DATASET@$TEST_DATE--1m"
for subds in $TEST_SUBDATASETS
do
	VerifySnapNotExists "$DATASET/$subds@$TEST_DATE--1m"
done
ItReturns "CURRENT_DATE=$TEST_DATE $zfsnap snapshot -r $DATASET 2> /dev/null" 0
for subds in $TEST_SUBDATASETS
do
	DestroySnap "$DATASET/$subds@$TEST_DATE--1m"
done
DestroySnap "$DATASET@$TEST_DATE--1m"

TEST_DATE="2020-03-01_10.00.00"
set -- $TEST_SUBDATASETS
EXCLUDED_SUBDS="$1"
shift
INCLUDED_SUBDS="$*"

echo ""
echo "Recursive snapshot (-r) skips com.sun:auto-snapshot=false"
ItReturns "$zfs set com.sun:auto-snapshot=false $DATASET/$EXCLUDED_SUBDS" 0
ItReturns "CURRENT_DATE=$TEST_DATE $zfsnap snapshot -r $DATASET 2> /dev/null" 0
VerifySnapNotExists "$DATASET/$EXCLUDED_SUBDS@$TEST_DATE--1m"
for subds in $INCLUDED_SUBDS
do
	DestroySnap "$DATASET/$subds@$TEST_DATE--1m"
done
DestroySnap "$DATASET@$TEST_DATE--1m"

echo ""
echo "Non-recursive snapshot skips com.sun:auto-snapshot=false"
ItReturns "CURRENT_DATE=$TEST_DATE $zfsnap snapshot $DATASET/$EXCLUDED_SUBDS 2> /dev/null" 0
VerifySnapNotExists "$DATASET/$EXCLUDED_SUBDS@$TEST_DATE--1m"
ItReturns "$zfs inherit com.sun:auto-snapshot $DATASET/$EXCLUDED_SUBDS" 0

ExitTests
