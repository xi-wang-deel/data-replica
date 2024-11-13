view: rpt_product_pipeline_stage_analysis {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_machine_learning.rpt_product_pipeline_stage_analysis
   -- if prod -- analytics.rpt_machine_learning.rpt_product_pipeline_stage_analysis
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'DANIEL_KO' ;;
## Created date:11/11/24;;
## Updated date:11/11/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pre_qualification_closed_won_ratio {
    type: number
    sql: ${TABLE}.pre_qualification_closed_won_ratio ;;
    description: ""
  }

  dimension: sales_qualified_closed_won_ratio {
    type: number
    sql: ${TABLE}.sales_qualified_closed_won_ratio ;;
    description: "Winrate for Salesforce opportunities 6 months after sales_qualified_date"
  }

  dimension: evaluation_closed_won_ratio {
    type: number
    sql: ${TABLE}.evaluation_closed_won_ratio ;;
    description: ""
  }

  dimension: proposal_negotiation_closed_won_ratio {
    type: number
    sql: ${TABLE}.proposal_negotiation_closed_won_ratio ;;
    description: ""
  }

  dimension: mutual_agreement_closed_won_ratio {
    type: number
    sql: ${TABLE}.mutual_agreement_closed_won_ratio ;;
    description: ""
  }

  dimension: onboarding_closed_won_ratio {
    type: number
    sql: ${TABLE}.onboarding_closed_won_ratio ;;
    description: ""
  }

  dimension: days_pre_qualification_to_sales_qualified {
    type: number
    sql: ${TABLE}.days_pre_qualification_to_sales_qualified ;;
    description: ""
  }

  dimension: days_sales_qualified_to_evaluation {
    type: number
    sql: ${TABLE}.days_sales_qualified_to_evaluation ;;
    description: ""
  }

  dimension: days_evaluation_to_proposal_negotiation {
    type: number
    sql: ${TABLE}.days_evaluation_to_proposal_negotiation ;;
    description: ""
  }

  dimension: days_proposal_negotiation_to_mutual_agreement {
    type: number
    sql: ${TABLE}.days_proposal_negotiation_to_mutual_agreement ;;
    description: ""
  }

  dimension: days_mutual_agreement_to_onboarding {
    type: number
    sql: ${TABLE}.days_mutual_agreement_to_onboarding ;;
    description: ""
  }

  dimension: days_onboarding_to_closed_won {
    type: number
    sql: ${TABLE}.days_onboarding_to_closed_won ;;
    description: ""
  }

  dimension: days_pre_qualification_to_onboarding {
    type: number
    sql: ${TABLE}.days_pre_qualification_to_onboarding ;;
    description: ""
  }

  dimension: days_sales_qualified_to_onboarding {
    type: number
    sql: ${TABLE}.days_sales_qualified_to_onboarding ;;
    description: ""
  }

  dimension: days_evaluation_to_onboarding {
    type: number
    sql: ${TABLE}.days_evaluation_to_onboarding ;;
    description: ""
  }

  dimension: days_proposal_negotiation_to_onboarding {
    type: number
    sql: ${TABLE}.days_proposal_negotiation_to_onboarding ;;
    description: ""
  }

  dimension: days_pre_qualification_to_closed_won {
    type: number
    sql: ${TABLE}.days_pre_qualification_to_closed_won ;;
    description: ""
  }

  dimension: days_sales_qualified_to_closed_won {
    type: number
    sql: ${TABLE}.days_sales_qualified_to_closed_won ;;
    description: ""
  }

  dimension: days_evaluation_to_closed_won {
    type: number
    sql: ${TABLE}.days_evaluation_to_closed_won ;;
    description: ""
  }

  dimension: days_proposal_negotiation_to_closed_won {
    type: number
    sql: ${TABLE}.days_proposal_negotiation_to_closed_won ;;
    description: ""
  }

  dimension: days_mutual_agreement_to_closed_won {
    type: number
    sql: ${TABLE}.days_mutual_agreement_to_closed_won ;;
    description: ""
  }

  dimension: product_code {
    type: string
    sql: ${TABLE}.product_code ;;
    description: "The type of product the line item is for, eg 'EOR', 'IC'"
    }

    dimension: opportunity_type {
    type: string
    sql: ${TABLE}.opportunity_type ;;
    description: "One of:
    - New Business
    - Existing Business
    - Expansion CSM
    - Partner Referral
    - Partnership Opportunity
    - Alliance Opportunity
    - Latam Partnership"
  }

  dimension: total_opportunities {
    type: number
    sql: ${TABLE}.total_opportunities ;;
    description: "Total number of opportunities in 2 months at product_code/opportunity_type grain"
  }

#}

}
