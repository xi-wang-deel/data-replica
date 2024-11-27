include: "/looker/views/dbt_mobility/base/rpt_mobility_customer_h1b_activity.view.lkml"
view: +rpt_mobility_customer_h1b_activity {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [employer,
            last_request_year,
            has_mobility_case,
            total_h1b_approvals]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: has_organization {
    type: yesno
    sql: ${organization_id} is not null ;;
    description: "Boolean for the employer having an org with Deel"
  }

  dimension: has_prospect {
    type: yesno
    sql: ${prospect_id} is not null ;;
    description: "Boolean for the employer having a prospect in Salesforce"
  }

  dimension: has_opportunity {
    type: yesno
    sql: ${opportunity_id} is not null ;;
    description: "Boolean for the employer having an opportunity in Salesforce"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of organizations"
  }

  measure: number_mobility_organizations {
    type: count_distinct
    sql: case when ${has_mobility_case} then ${organization_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of organizations that created a mobility case"
  }

  measure: number_employers {
    type: count_distinct
    sql: ${employer} ;;
    drill_fields: [detail*]
    description: "Measure for the number of clients"
  }

  measure: number_prospects {
    type: count_distinct
    sql: ${prospect_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of prospects"
  }

  measure: number_opportunities {
    type: count_distinct
    sql: ${opportunity_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of opportunities"
  }

  measure: sum_h1b_approvals {
    type: sum
    sql: ${total_h1b_approvals} ;;
    drill_fields: [detail*]
    description: "Measure for the number of visa approvals"
  }


}
