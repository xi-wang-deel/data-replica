view: dim_mobility_revenue_breakdown {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.dim_mobility_revenue_breakdown
   -- if prod -- analytics.mobility.dim_mobility_revenue_breakdown
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/30/25;;
## Updated date:01/30/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.invoice_id ;;
    description: "Identifier of the payment statement/parent invoice that is the source of this revenue"
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    description: "Case identifier linked to this invoice"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country of the case/contract"
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}.deel_region ;;
    description: "Deel Region of the case/contract"
  }

  dimension: mobility_solutions_consultant {
    type: string
    sql: ${TABLE}.mobility_solutions_consultant ;;
    description: "Immigration owner of the account attached to the revenue"
  }

  dimension: mobility_solutions_consultant_id {
    type: string
    sql: ${TABLE}.mobility_solutions_consultant_id ;;
    description: "Immigration owner Id of the account attached to the revenue"
  }

  dimension: revenue_visa_type {
    type: string
    sql: ${TABLE}.visa_type ;;
    description: "Type of the visa mobility"
  }

  dimension: standalone_eor_revenue {
    type: string
    sql: ${TABLE}.standalone_eor_revenue ;;
    description: "Field that states if the revenue comes from an EOR contract/service or from a standalone (other contract type)"
  }

  dimension: is_top_10_country {
    type: yesno
    sql: ${TABLE}.is_top_10_country ;;
    description: "Is the country in the top 10 in terms of revenue volume in the past 6 months"
  }

  dimension: is_top_10_visa_type {
    type: yesno
    sql: ${TABLE}.is_top_10_visa_type ;;
    description: "Is the visa type in the top 10 in terms of revenue volume in the past 6 months"
  }

  dimension: case_type_name {
    type: string
    sql: ${TABLE}.case_type_name ;;
    description: "Type of the revenue case"
  }

  dimension: case_status {
    type: string
    sql: ${TABLE}.case_status ;;
    description: "Status of the revenue case"
  }

  dimension: is_application_case {
    type: yesno
    sql: ${TABLE}.is_application_case ;;
    description: "Boolean for the revenue case being visa application"
  }

  dimension: is_case_completed {
    type: yesno
    sql: ${TABLE}.is_case_completed ;;
    description: "Boolean for the case being completed"
  }

  dimension: applicant_type {
    type: string
    sql: ${TABLE}.applicant_type ;;
    description: "Applicant type for the revenue case"
  }

  dimension: has_previous_case {
    type: yesno
    sql: ${TABLE}.has_previous_case ;;
    description: "Did the case applicant have a case before"
  }


#}

}
