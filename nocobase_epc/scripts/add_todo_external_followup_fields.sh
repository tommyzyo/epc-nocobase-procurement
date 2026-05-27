#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${NOCOBASE_URL:-http://127.0.0.1:13000/api}"
ENV_NAME="${NOCOBASE_ENV:-epcdeliveryapp}"
if [ -n "${NODE22_BIN_DIR:-}" ]; then
  PATH="$NODE22_BIN_DIR:$PATH"
fi

nb_field() {
  nb api data-modeling fields apply \
    --collection-name epcTodoItems \
    --name "$1" \
    --title "$2" \
    --interface "$3" \
    "${@:4}" \
    -e "$ENV_NAME" \
    --api-base-url "$BASE_URL" \
    -j >/dev/null
}

nb_field externalSourceType 外部信息类型 select --enum '[
  {"label":"询价反馈","value":"询价反馈","color":"blue"},
  {"label":"总包反馈","value":"总包反馈","color":"purple"},
  {"label":"商务信息","value":"商务信息","color":"green"},
  {"label":"资料附件","value":"资料附件","color":"cyan"},
  {"label":"风险问题","value":"风险问题","color":"red"}
]'
nb_field externalOrganization 外部单位 input
nb_field externalContact 外部联系人 input
nb_field externalPhone 联系电话 input
nb_field externalSummary 反馈摘要 textarea
nb_field externalQuotedAmount 报价金额 number
nb_field externalDeliveryNote 交期说明 input
nb_field nextFollowUpAt 下次跟进日期 date

echo "epcTodoItems external follow-up fields applied."
