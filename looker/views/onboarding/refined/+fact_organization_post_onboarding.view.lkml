include: "../base/fact_organization_post_onboarding.view.lkml"
view: +fact_organization_post_onboarding {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [organization_id,
      product,
      is_adopted_now,
      has_ever_adopted
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: Total_organizations{
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
  }

  measure: Total_ever_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [has_ever_adopted: "Yes"]
    description: "Measure for the total number of organizations that have ever adopted the product"
    drill_fields: [detail*]
  }

  measure: Total_currently_adopted_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_adopted_now: "Yes"]
    description: "Measure for the total number of organizations have currently adopted de product"
    drill_fields: [detail*]
  }

  measure: Total_adopted_organizations_after_30_days {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_adopted_30_days_after_onboarding: "Yes"]
    description: "Measure for the total number of organizations that adopted the product in the first 30 days after onboarding"
    drill_fields: [detail*]
  }

  measure: Total_adopted_organizations_after_90_days {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_adopted_90_days_after_onboarding: "Yes"]
    description: "Measure for the total number of organizations that adopted the product in the first 90 days after onboarding"
    drill_fields: [detail*]
  }

  measure: Total_adopted_organizations_after_180_days {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_adopted_180_days_after_onboarding: "Yes"]
    description: "Measure for the total number of organizations that adopted the product in the first 180 days after onboarding"
    drill_fields: [detail*]
  }

  measure: total_active_contracts_after_30_days {
    type: sum
    sql: ${active_contracts_30_days_after_onboarding};;
    drill_fields: [detail*]
  }

  measure: total_active_contracts_after_90_days {
    type: sum
    sql: ${active_contracts_90_days_after_onboarding};;
    drill_fields: [detail*]
  }

  measure: total_active_contracts_after_180_days {
    type: sum
    sql: ${active_contracts_180_days_after_onboarding};;
    drill_fields: [detail*]
  }

  measure: total_revenue_after_30_days {
    type: sum
    sql: ${revenue_30_days_after_onboarding};;
    drill_fields: [detail*]
  }

  measure: total_revenue_after_90_days {
    type: sum
    sql: ${revenue_90_days_after_onboarding};;
    drill_fields: [detail*]
  }

  measure: total_revenue_after_180_days {
    type: sum
    sql: ${revenue_180_days_after_onboarding};;
    drill_fields: [detail*]
  }

}
