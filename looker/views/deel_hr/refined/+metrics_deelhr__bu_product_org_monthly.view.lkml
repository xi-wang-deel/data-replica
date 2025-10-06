include: "../base/metrics_deelhr__bu_product_org_monthly.view.lkml"

view: +metrics_deelhr__bu_product_org_monthly {

###############################################
#----Deel HR MEASURES & Custom Dimensions ----#
###############################################

dimension: total_revenue_engage_and_plugins_mrr_in_usd {
  type: number
  sql: ${total_revenue_deel_plugins_mrr_in_usd}+${total_revenue_deel_engage_mrr_in_usd} ;;
  group_label: "Plugins"
  description: "The total monthly recurring revenue (MRR) in USD generated from Deel Plugins + Deel Engage subscriptions."
}

##### METRICS #####
measure: revenue_deel_plugins_mrr_in_usd {
  group_label: "Plugins"
  description: "The total monthly recurring revenue (MRR) in USD generated from Deel Plugins subscriptions."
  type: sum
  sql: ${total_revenue_deel_plugins_mrr_in_usd} ;;
}

measure: revenue_deel_engage_mrr_in_usd {
  group_label: "Plugins"
  description: "The total monthly recurring revenue (MRR) in USD generated from Deel Engage subscriptions."
  type: sum
  sql: ${total_revenue_deel_engage_mrr_in_usd} ;;
}

measure: revenue_engage_and_plugins_mrr_in_usd {
  group_label: "Plugins"
  description: "The total monthly recurring revenue (MRR) in USD generated from Deel Plugins + Deel Engage subscriptions."
  type: sum
  sql: ${total_revenue_engage_and_plugins_mrr_in_usd} ;;
}

}
