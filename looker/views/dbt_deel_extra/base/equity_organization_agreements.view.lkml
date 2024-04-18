view: equity_organization_agreements {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.equity_organization_agreements
    -- if prod -- analytics.dbt_deel_extra.equity_organization_agreements
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:03/05/24;;
## Updated date:03/05/24;;
## Description:'';;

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
    group_label: "Equity organization agreement"
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "'Unique key'
    "
  }

  dimension: equity_organization_agreement_id {
    group_label: "Equity organization agreement"
    type: number
    sql: ${TABLE}.equity_organization_agreement_id ;;
    description: "PK of the table"
  }

  dimension: public_id {
    group_label: "Equity organization agreement"
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: organization_id {
    group_label: "Equity organization agreement"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the organization"
  }

  dimension: file_id {
    group_label: "Equity organization agreement"
    type: number
    sql: ${TABLE}.file_id ;;
    description: "Reference to the file"
  }

  dimension: hris_profile_id {
    group_label: "Equity organization agreement"
    type: number
    sql: ${TABLE}.hris_profile_id ;;
    description: "Reference to the hris profile"
  }

  dimension: type {
    group_label: "Equity organization agreement"
    type: string
    sql: ${TABLE}.type ;;
    description: "Agreement type"
  }

  dimension: status {
    group_label: "Equity organization agreement"
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the agreement"
  }

  dimension: created_as_type {
    group_label: "Equity organization agreement"
    type: string
    sql: ${TABLE}.created_as_type ;;
    description: "Indicates whether the agreement was created as already signed or as custom or regular"
  }

  dimension: exhibit_letter {
    group_label: "Equity organization agreement"
    type: string
    sql: ${TABLE}.exhibit_letter ;;
    description: "Exhibit letter value of the exhibit_letter agreement type"
  }

  dimension: section_number {
    group_label: "Equity organization agreement"
    type: string
    sql: ${TABLE}.section_number ;;
    description: "Section number of the addendum agreement type created as standard one."
  }

  dimension: is_equity_enabled_eor_profile {
    type: yesno
    group_label: "Equity organization agreement"
    sql: ${TABLE}.is_equity_enabled_eor_profile ;;
    description: "Boolean returns true if hris profile is an eor equity enabled hris profile"
  }

  dimension: is_enabled_as_deel_grant {
    type: yesno
    group_label: "Equity organization agreement"
    sql: ${TABLE}.is_enabled_as_deel_grant ;;
    description: "Flag that indicate if the organization is enabled to Equity service"
  }

  dimension: is_enabled_as_direct_grant {
    type: yesno
    group_label: "Equity organization agreement"
    sql: ${TABLE}.is_enabled_as_direct_grant ;;
    description: "Flag that indicate if the organization is enabled to Equity service with Direct Grant"
  }

  dimension: price_per_eor {
    type: number
    group_label: "Equity organization agreement"
    sql: ${TABLE}.price_per_eor ;;
    description: "Price per EOR of the terms_and_conditions agreement type"
  }

  dimension_group: created {
    type: time
    group_label: "Equity organization agreement"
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
    description: "Date when the agreement was created"
  }

  dimension_group: enabled_as_direct_grant {
    type: time
    group_label: "Equity organization agreement"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.enabled_as_direct_grant_date ;;
    description: "Date when the organization was enabled to Equity service with Direct Grant"
  }

  dimension_group: disabled_as_direct_grant {
    type: time
    group_label: "Equity organization agreement"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.disabled_as_direct_grant_date ;;
    description: "Date when the organization was disabled to Equity service with Direct Grant"
  }

  dimension_group: enabled_as_deel_grant {
    type: time
    group_label: "Equity organization agreement"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.enabled_as_deel_grant_date ;;
    description: "Date when the organization was enabled to Equity service with Deel Grant"
  }

  dimension_group: disabled_as_deel_grant {
    type: time
    group_label: "Equity organization agreement"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.disabled_as_deel_grant_date ;;
    description: "Date when the organization was disabled to Equity service with Deel Grant"
  }

  dimension_group: updated {
    type: time
    group_label: "Equity organization agreement"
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
    description: "Date when the agreement was last updated"
  }

  dimension_group: signed {
    type: time
    group_label: "Equity organization agreement"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.signed_at ;;
    description: "Agreement effective date"
  }

  dimension_group: date_of_msa {
    type: time
    group_label: "Equity organization agreement"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_of_msa ;;
    description: "The Master Service Agreement date of the terms_and_conditions and addendum types"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    group_label: "Equity organization agreement"
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: count_hris_profiles {
    group_label: "Equity organization agreement"
    type: count_distinct
    sql: ${hris_profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct hris profiles"
  }

  measure: count_organizations {
    group_label: "Equity organization agreement"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct organziations"
  }

  measure: count_equity_organization_agreements {
    group_label: "Equity organization agreement"
    type: count_distinct
    sql: ${equity_organization_agreement_id} ;;
    drill_fields: [detail*]
    description: "Count distinct equity organization agreements"
  }

#}

}
