view: tax_data {
  sql_table_name:
   -- if dev -- dev_analytics.shield.tax_data
   -- if prod -- analytics.shield.tax_data
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:03/18/25;;
## Updated date:04/02/25;;

## Description:'This view contains more detailed information on the COR AU Workers Pension/tax funds from their questionnaire';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: tax_data_id {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.tax_data_id ;;
    description: "PK of the table"
  }

  dimension: profile_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.profile_id ;;
    description: "Reference to the Profile whom the tax data is for"
  }

  dimension: contract_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Reference to the Contract with respect to which the tax data is for"
  }

  dimension: tax_data_type {
    type: string
    group_label: "Tax Data Info"
    sql: ${TABLE}.tax_data_type ;;
    description: "The type of the tax data (SMSF, APRA_RSA, BY_EMPLOYER)"
  }

  dimension: fund_name {
    group_label: "Tax Data Info"
    type: string
    sql: ${TABLE}.fund_name ;;
    description: "Information pulled if the client informs 'The Funds I nominate'."
  }

  dimension: smsf_name {
    group_label: "Tax Data Info"
    type: string
    sql: ${TABLE}.smsf_name ;;
    description: "Info pulled if the client informs 'SMSF'."
  }

  dimension: usi {
    group_label: "Tax Data Info"
    type: string
    sql: ${TABLE}.usi ;;
    description: "USI number"
  }

  dimension: smsf_street {
    group_label: "Tax Data Info"
    type: string
    sql: ${TABLE}.smsf_street ;;
    description: "Street pulled if the client informs 'SMSF'."
  }

  dimension: smsf_state {
    group_label: "Tax Data Info"
    type: string
    sql: ${TABLE}.smsf_state ;;
    description: "State pulled if the client informs 'SMSF'."
  }

  dimension: smsf_zip {
    group_label: "Tax Data Info"
    type: string
    sql: ${TABLE}.smsf_zip ;;
    description: "ZIP pulled if the client informs 'SMSF'."
  }

  dimension: fund_abn_number {
    group_label: "Tax Data Info"
    type: number
    sql: ${TABLE}.fund_abn_number ;;
    description: "Abn number pulled if the client informs 'The Funds I nominate'."
  }

  dimension: super_fund_membership_number {
    group_label: "Tax Data Info"
    type: number
    sql: ${TABLE}.super_fund_membership_number ;;
    description: "Super fund membership number pulled if the client informs 'The Funds I nominate'."
  }

  dimension: tfn {
    group_label: "Tax Data Info"
    type: number
    sql: ${TABLE}.tfn ;;
    description: "TFN number"
  }

  dimension: smsf_abn_number {
    group_label: "Tax Data Info"
    type: number
    sql: ${TABLE}.smsf_abn_number ;;
    description: "Smsf abn number pulled if the client informs 'SMSF'."
  }

  dimension: smsf_account_number {
    group_label: "Tax Data Info"
    type: number
    sql: ${TABLE}.smsf_account_number ;;
    description: "Smsf account number pulled if the client informs 'SMSF'."
  }

  dimension_group: created_at {
    type: time
    group_label: "Tax Data Dates"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the record is created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "Tax Data Dates"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the record is updated"
  }

#}

}
