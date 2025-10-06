view: rpt_mobility_customer_h1b_activity {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_mobility.rpt_mobility_customer_h1b_activity
   -- if prod -- analytics.rpt_mobility.rpt_mobility_customer_h1b_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: employer {
    type: string
    primary_key: yes
    sql: ${TABLE}.employer ;;
    description: "name of the company"
  }

  dimension: total_h1b_approvals {
    type: number
    sql: ${TABLE}.total_h1b_approvals ;;
    description: "How many approvals the employer achieved"
  }

  dimension: last_request_year {
    type: number
    sql: ${TABLE}.last_request_year ;;
    description: "Last fiscal year the employer requested a visa"
  }

  dimension: prospect_id {
    type: string
    sql: ${TABLE}.prospect_id ;;
    description: "Hash of contact_id and lead_id, representing an individual who has connected with our marketing content in some way"
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "Identifier for an opportunity in Salesforce"
  }

  dimension: has_mobility_case {
    type: yesno
    sql: ${TABLE}.has_mobility_case ;;
    description: "Boolean for the employer having requested a mobility case before"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

#}

}
