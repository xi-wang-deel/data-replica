view: fact_organization_christmas_early_payout {
  label: "fact_organization_christmas_early_payout"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_organization_christmas_early_payout
   -- if prod -- analytics.payroll.fact_organization_christmas_early_payout
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 2024-11-13;;
## Updated date: 2024-11-13;;
## Description: Fact model with records that stores early payout opts for organization on christmas every year therefore one organization ID could have more than one record;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      organization_id,
      early_payout_adoption_year,
      is_early_payout_adopted,
      created_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_christmas_early_payout_id {
    primary_key: yes
    hidden: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.organization_christmas_early_payout_id ;;
    description: "Table PK"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization entity"
  }

  dimension: profile_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.profile_id ;;
    description: "The profile who opted in or out. Reference to the Profile entity"
  }

  dimension: early_payout_adoption_year {
    type: string
    group_label: "Early Payout"
    sql: ${TABLE}.early_payout_adoption_year ;;
    description: "Year on which the organization decide to opt out"
  }

  dimension: is_early_payout_adopted {
    type: yesno
    group_label: "Early Payout"
    sql: ${TABLE}.is_early_payout_adopted ;;
    description: "TRUE If the organization decide to opt in early payout in Christmas payroll"
  }

  dimension_group: created {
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
    description: "Date when the record was created"
  }

  dimension_group: updated {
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
    description: "Last time the records was updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_organization {
    label: "Count Organization"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
  }


#}

}
