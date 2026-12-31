#!/bin/sh
set -eu

source_file="$(dirname "$0")/../antforest/AntForestManager.m"

echo "[1/5] Checking callbackId task RPC metadata tracker..."
grep -Fq 'afRegisterTaskRpcMeta(' "$source_file"
grep -Fq 'afConsumeTaskRpcMeta(' "$source_file"
grep -Fq 'sPendingTaskRpcMeta' "$source_file"
grep -Fq 'sTaskAltReqTypeTried' "$source_file"

echo "[2/5] Checking isolated callbackId prefixes..."
grep -Fq 'rpc_af_legacy_antiep_apply_' "$source_file"
grep -Fq 'rpc_af_legacy_antiep_fin_' "$source_file"
grep -Fq 'rpc_af_legacy_antiep_adfin_' "$source_file"
grep -Fq 'rpc_af_legacy_antiep_rcv_' "$source_file"
grep -Fq 'rpc_af_task_apply_og_' "$source_file"
grep -Fq 'rpc_af_task_ogfin_' "$source_file"
grep -Fq 'rpc_af_task_ogrcv_' "$source_file"
grep -Fq 'rpc_af_task_altfin_' "$source_file"
grep -Fq 'rpc_af_farm_fin_' "$source_file"
grep -Fq 'rpc_af_farm_drawfin_' "$source_file"

echo "[3/5] Checking OpenGreen H5 requestType and automatic RPC fallback..."
grep -Fq 'NSString *ogRequestType = @"H5";' "$source_file"
grep -Fq 'finishVitalityTaskWithFallbackRequestType:' "$source_file"

echo "[4/5] Checking receiveVitalityTaskAward has no raw _doFlushMessageQueue calls..."
if sed -n '/^-(void)receiveVitalityTaskAward:/,/^-(void)receiveOceanTaskAward:/p' "$source_file" | grep -Fq '[bridge _doFlushMessageQueue:'; then
    echo "ERROR: raw [bridge _doFlushMessageQueue:] still present in receiveVitalityTaskAward:"
    exit 1
fi

echo "[5/6] Checking one-time daily failed cache reset migration and farm finish guard..."
grep -Fq 'vitality_failed_reset_v333_rpc_h5_fix1' "$source_file"
grep -Fq '[cbIdFarm hasPrefix:@"rpc_af_farm_fin_"]' "$source_file"
grep -Fq '[cbIdFarm hasPrefix:@"rpc_af_farm_drawfin_"]' "$source_file"

echo "[6/6] Checking structured task diagnostic probe and file export..."
header_file="$(dirname "$0")/../antforest/AntForestManager.h"
entry_file="$(dirname "$0")/../PortEntry.m"
grep -Fq 'enableTaskDiagProbe' "$header_file"
grep -Fq 'recordTaskSkipModule:' "$source_file"
grep -Fq 'recordTaskRpcDiag:' "$source_file"
grep -Fq 'resetDailyFailedTasksAndRescan' "$source_file"
grep -Fq 'afSanitizeDiagText' "$source_file"
grep -Fq 'AntForestTaskDiag.log' "$source_file"
grep -Fq 'UIActivityViewController' "$entry_file"
grep -Fq 'toggleTaskDiagProbe:' "$entry_file"

echo "[7/7] Checking round-2 diag probe fixes (shortWin, applyTask, manor, farm)..."
grep -Fq 'if (isFarmScene || isDodoScene)' "$source_file"
grep -Fq '[opType containsString:@"finishTaskopengreen"]' "$source_file"
grep -Fq 'isSafeManorViewBrowse' "$source_file"
grep -Fq 'COUNT_DOWN' "$source_file"
grep -Fq 'tpJumpDelayIndex' "$source_file"
grep -Fq 'afeifengshouji' "$source_file"

echo "PASS: All RPC 400000040 / H5 fallback / diag probe checks passed!"
