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
grep -Fq 'rpc_af_task_ogfin_' "$source_file"
grep -Fq 'rpc_af_task_ogrcv_' "$source_file"
grep -Fq 'rpc_af_task_altfin_' "$source_file"
grep -Fq 'rpc_af_farm_fin_' "$source_file"
grep -Fq 'rpc_af_farm_drawfin_' "$source_file"
if sed -n '/^-(void)applyVitalityTask:/,/^-(void)applyOceanTask:/p' "$source_file" | grep -Fq 'com.alipay.antieptask.applyTaskopengreen'; then
    echo "ERROR: applyTaskopengreen should be removed from applyVitalityTask: (causes gateway 3000)"
    exit 1
fi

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

echo "[7/8] Checking round-2 diag probe fixes (shortWin, applyTask, manor, farm)..."
grep -Fq 'if (isFarmScene || isDodoScene)' "$source_file"
grep -Fq '[opType containsString:@"finishTaskopengreen"]' "$source_file"
grep -Fq 'isSafeManorViewBrowse' "$source_file"
grep -Fq 'COUNT_DOWN' "$source_file"
grep -Fq 'tpJumpDelayIndex' "$source_file"
grep -Fq 'afeifengshouji' "$source_file"

echo "[8/8] Checking ad-task unlocks and AF_BUILD_TAG versioning..."
if sed -n '/^static BOOL afGbIsHardBlockedTask(/,/^}/p' "$source_file" | grep -Fq 'XLIGHT_MIXED_'; then
    echo "ERROR: XLIGHT_MIXED_ is still hard-blocked in afGbIsHardBlockedTask"
    exit 1
fi
grep -Fq 'rpc_af_farm_adfin_' "$source_file"
grep -Fq 'rpc_manor_adfin_' "$source_file"
grep -Fq 'GB_FINISH_OK' "$source_file"
grep -Fq 'isBrowseCouponWaimai' "$source_file"
grep -Fq 'vitality_failed_reset_v333_b4_adfix' "$source_file"
grep -Fq 'BATCH_CAP_NEXT_ROUND' "$source_file"
grep -Fq 'LOCAL_FILTER_DRAW' "$source_file"
grep -Fq 'AF_BUILD_TAG' "$entry_file"
grep -Fq 'afBuildTagString' "$entry_file"
makefile="$(dirname "$0")/../Makefile"
grep -Fq 'BUILD_TAG ?=' "$makefile"
grep -Fq 'CFLAGS_EXTRA' "$makefile"

echo "[9/9] Checking round-5 log fixes, module snapshots, and manual rerun UI..."
grep -Fq 'sDailyServerMaxedKeys' "$source_file"
grep -Fq 'isNumericTbScene' "$source_file"
grep -Fq '_zh_' "$source_file"
grep -Fq 'FLOAT_LAYER_LIMIT' "$source_file"
grep -Fq 'sLastFarmBalloonLogAt' "$source_file"
grep -Fq 'vitality_failed_reset_v333_b8_fix' "$source_file"
grep -Fq '![lowerType containsString:@"guangao"]' "$source_file"
grep -Fq 'jumpAction=userGrowth' "$source_file"
grep -Fq 'recordModuleTaskSnapshot:' "$header_file"
grep -Fq 'taskSnapshotSummaryForModule:' "$header_file"
grep -Fq 'rerunTasksForModule:' "$header_file"
grep -Fq 'rerunAllEnabledModules' "$header_file"
grep -Fq 'recordModuleTaskSnapshot:' "$source_file"
grep -Fq 'taskSnapshotSummaryForModule:' "$source_file"
grep -Fq 'rerunTasksForModule:' "$source_file"
grep -Fq 'rerunAllEnabledModules' "$source_file"
grep -Fq 'sLastFarmEntryLogAt' "$entry_file"
grep -Fq 'rerunCurrentPageTasks:' "$entry_file"
grep -Fq 'rerunAllModuleTasks:' "$entry_file"
grep -Fq 'showCurrentModuleTasks:' "$entry_file"
grep -Fq '重跑当前页' "$entry_file"
grep -Fq '重跑全部模块' "$entry_file"

echo "[10/10] Checking round-6 b9 log fixes, helper consolidation, and auto-scroller removal..."
grep -Fq 'sLastAIFishRescueOkLogAt' "$source_file"
grep -Fq 'if ([sc containsString:@"AIFISH"]) return @"AIFISH";' "$source_file"
grep -Fq 'afGbIsXlightBrowseTask' "$source_file"
grep -Fq 'afModuleDisplayTag' "$source_file"
grep -Fq '逛好物' "$source_file"
grep -Fq '精选商品' "$source_file"
for removed in \
    'startAdBrowseAutoPilotForModule:' \
    'installAdBrowseAutoScroller' \
    'isAdBrowseCountdownPage' \
    'toggleAdBrowseAutoPilot:' \
    'XLIGHT_SNIFF' \
    '自动滑屏刷广告'; do
    if grep -Fq "$removed" "$header_file" "$source_file" "$entry_file"; then
        echo "ERROR: removed auto-scroller/sniff marker still present: $removed"
        exit 1
    fi
done

echo "[11/11] Checking Ant Village and Alipay Member Sign pure-RPC integrations..."
grep -Fq 'enableAutoAntVillage' "$header_file"
grep -Fq 'isVillageURL:' "$header_file"
grep -Fq 'handleVillageResponse:' "$header_file"
grep -Fq 'enableAutoMemberSign' "$header_file"
grep -Fq 'com.alipay.antstall.self.home' "$source_file"
grep -Fq 'com.alipay.adexchange.ad.facade.xlightPlugin' "$source_file"
grep -Fq 'com.alipay.adtask.biz.mobilegw.service.interaction.finish' "$source_file"
grep -Fq 'openDailyAnswer.submitAnswer' "$source_file"
grep -Fq 'ANTSTALL_TASK' "$source_file"
grep -Fq 'queryMemberSigninCalendar' "$source_file"
grep -Fq 'queryPointCert' "$source_file"
grep -Fq 'receivePointByUser' "$source_file"
grep -Fq 'showAntVillageOptions' "$entry_file"
grep -Fq 'toggleAutoAntVillage:' "$entry_file"
grep -Fq 'toggleAutoMemberSign:' "$entry_file"
grep -Fq 'isVillageResponse:' "$entry_file"
grep -Fq 'handleMemberSignResponse:' "$entry_file"

echo "PASS: All RPC 400000040 / H5 fallback / diag probe / ad-task / build-tag / rerun / cleanup / village / member checks passed!"
