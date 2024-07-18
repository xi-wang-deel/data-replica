view: fact_organization_monthly {

  fields_hidden_by_default: yes
  sql_table_name:
   -- if dev -- analytics.dbt_core.fact_organization_product_monthly
   -- if prod -- analytics.dbt_core.fact_organization_product_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ELIJAH_EVANS' ;;
## Created date:07/17/24;;
## Updated date:07/17/24;;
## Description:'

# We have prepared a model at the granularity of month and organization.
# This modeling will aggregate many different data objects onto a single granularity for end-user consumption via our Looker Platform.
# This model contains non-additive GTM metrics to support the Fact Organization Product Monthly model.

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique id for a record. A surrogate key created from date (month), organization, and business unit, and primary product code."
  }

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    convert_tz: no
    datatype: date
    description: "Month that the activity happened for a given organization"
    sql: ${TABLE}."REPORTING_MONTH" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform       "
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: ""
  }

  dimension: account_owner_id {
    type: string
    sql: ${TABLE}.account_owner_id ;;
    description: ""
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "The region (region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "The sub_region (sub_region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "The segment (segment_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source."
  }

  dimension: opportunities_closed_won {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_closed_won ;;
    description: ""
  }

  dimension: opportunities_closed {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_closed ;;
    description: ""
  }

  dimension: opportunities_new_business_closed {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_closed ;;
    description: ""
  }

  dimension: opportunities_new_business_closed_won {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_closed_won ;;
    description: ""
  }

  dimension: opportunities_expansion_closed {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_expansion_closed ;;
    description: ""
  }

  dimension: opportunities_expansion_closed_won {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_expansion_closed_won ;;
    description: ""
  }

  dimension: opportunities_cross_sell_closed {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_cross_sell_closed ;;
    description: ""
  }

  dimension: opportunities_cross_sell_closed_won {
    type: number
    hidden: yes
    sql: ${TABLE}.opportunities_cross_sell_closed_won ;;
    description: ""
  }

#}

}
