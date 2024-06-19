view: contract_requirements {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_contracts.contract_requirements
   -- if prod -- analytics.dbt_deel_contracts.contract_requirements
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:06/13/24;;
## Updated date:06/13/24;;
## Description: 'This view shows the contract compliance document requirements that are set up in Admin. These are configured on a country x document x product level ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [

    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of contract requirement, composed of contract_requirement_id and product_type"
  }

  dimension: contract_requirement_id {
    type: number
    hidden: yes
    sql: ${TABLE}.contract_requirement_id ;;
    description: "PK of the table"
  }

  dimension: deel_fillable_template_id {
    type: number
    hidden: yes
    sql: ${TABLE}.deel_fillable_template_id ;;
    description: "Used to link it with a compliance deel fillable template"
  }

  dimension: product_type {
    type: string
    sql: ${TABLE}.product_type ;;
    description: ""
  }

  dimension: title {
    type: string
    sql: ${TABLE}.title ;;
    description: "title to display"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "country to use"
  }

  dimension: legal_status {
    type: string
    sql: ${TABLE}.legal_status ;;
    description: "Legal status of individual"
  }

  dimension: short_description {
    group_label: "Descriptions"
    type: string
    sql: ${TABLE}.description ;;
    description: "optional description"
  }

  dimension: long_description {
    group_label: "Descriptions"
    type: string
    sql: ${TABLE}.long_description ;;
    description: "Long description of contract requirement"
  }

  dimension: template {
    type: string
    sql: ${TABLE}.template ;;
    description: "Template string"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "State"
  }

  dimension: pages {
    type: number
    sql: ${TABLE}.pages ;;
    description: "Pages"
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
    description: "Category"
  }

  dimension: is_optional {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_optional ;;
    description: "Indicates if submission is optional"
  }

  dimension: is_deel_fillable {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.deel_fillable ;;
    description: "Whether a contract requirement is fillable through Deel’s platform or not."
  }

  dimension: is_deel_fillable_test_mode_enabled {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.deel_fillable_test_mode_enabled ;;
    description: "Flag to whether we are testing the ability of document to be filled on platform"
  }

  dimension: is_required_for_payroll {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_required_for_payroll ;;
    description: "Boolean showing whether it is required for payroll"
  }

  dimension: is_required_in_30_days {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_required_in_30_days ;;
    description: "Boolean showing whether it is required in 30 days"
  }

  dimension: is_obsolete {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.is_obsolete ;;
    description: "Whether is obsolete"
  }

  dimension: exclude_for_global_payroll {
    group_label: "Flags"
    type: yesno
    sql: ${TABLE}.exclude_for_global_payroll ;;
    description: "Whether to exclude for global payroll"
  }

  dimension_group: deleted_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deleted_at ;;
    description: ""
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "When the contract requirement was created"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "When the contract requirement was last updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
