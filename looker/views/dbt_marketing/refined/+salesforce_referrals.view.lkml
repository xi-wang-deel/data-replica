include: "/looker/views/dbt_marketing/base/salesforce_referrals.view.lkml"
view: +salesforce_referrals {

#######################
#   CUSTOM MEASURES   #
#######################

  measure: num_referrals {
    description: "Number of referrals"
    type: count
    drill_fields: [drill_set*]
  }

  measure: num_opportunities {
    description: "Number of converted opportunities"
    type: count
    filters: [
      opportunity_id: "-NULL"
    ]
  }

  measure: percent_converted {
    label: "% Converted to Opportunity"
    description: "% of referrals that have been converted into an opportunity"
    type: number
    sql: 1.0 * ${num_opportunities} / nullif(${num_referrals}, 0) ;;
    value_format_name: percent_1
  }
  ##########
  #--SETS--#
  ##########
  set: drill_set {
    fields: [referral_name, account_id, referral_stage, csm_id]
  }

}
