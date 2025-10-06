view: dim_taxes {
  label: "dim_taxes"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.dim_taxes
   -- if prod -- analytics.payroll.dim_taxes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date:08/22/25;;
## Updated date:08/22/25;;
## Description:'Dim model with tax dimensions';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: tax_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.tax_id ;;
    description: "Primary key, tax id of the tax type"
  }

  dimension: entity_rate_field_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.entity_rate_field_id ;;
    description: "related tax entity rate field id"
  }

  dimension: agency_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.agency_id ;;
    description: "FK to tax agency models"
  }

  dimension: tax_agency_id_field_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.tax_agency_id_field_id ;;
    description: "related registration output field"
  }

  dimension: jurisdiction_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.jurisdiction_id ;;
    description: "FK to tax_store.jurisdictions data"
  }

  dimension: tax_code {
    type: string
    group_label: "Tax Dimensions"
    sql: ${TABLE}.tax_code ;;
    description: "Code name of the tax"
  }

  dimension: tax_type {
    type: string
    group_label: "Tax Dimensions"
    sql: ${TABLE}.tax_type ;;
    description: "Type of the tax (e.g, EE vs ER)"
  }

  dimension: tax_name {
    type: string
    group_label: "Tax Dimensions"
    sql: ${TABLE}.tax_name ;;
    description: "Name of the tax"
  }

  dimension: agency_name {
    type: string
    group_label: "Tax Dimensions"
    sql: ${TABLE}.agency_name ;;
    description: "Tax registration agency name for internal system use"
  }

  dimension: display_name {
    type: string
    group_label: "Tax Dimensions"
    sql: ${TABLE}.display_name ;;
    description: "Agency's display name"
  }

  dimension: registration_name {
    type: string
    group_label: "Tax Dimensions"
    sql: ${TABLE}.registration_name ;;
    description: "Agency's registration name"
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
    description: "Tax type created at timestamp"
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
    description: "Tax type updated at timestamp"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure:count {
    type: count
  }

#}


}
