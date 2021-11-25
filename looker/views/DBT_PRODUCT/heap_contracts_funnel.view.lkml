view: heap_contracts_funnel {
  sql_table_name: "DBT_PRODUCT"."HEAP_CONTRACTS_FUNNEL"
    ;;

  dimension: action_type {
    type: string
    sql: ${TABLE}."ACTION_TYPE" ;;
  }

  dimension_group: date_x {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."SESSION_DATE" ;;
  }

  dimension: users_agreed {
    type: number
    sql: ${TABLE}."USERS_AGREED" ;;
    hidden:  yes
  }

  dimension: users_benefits {
    type: number
    sql: ${TABLE}."USERS_BENEFITS" ;;
    hidden:  yes
  }

  dimension: users_create_contract {
    type: number
    sql: ${TABLE}."USERS_CREATE_CONTRACT" ;;
    hidden:  yes
  }

  dimension: users_started_creating {
    type: number
    sql: ${TABLE}."USERS_STARTED_CREATING" ;;
    hidden:  yes
  }

  dimension: users_define_dates {
    type: number
    sql: ${TABLE}."USERS_DEFINE_DATES" ;;
    hidden:  yes
  }

  dimension: users_general_info {
    type: number
    sql: ${TABLE}."USERS_GENERAL_INFO" ;;
    hidden:  yes
  }

  dimension: users_invited_contractor {
    type: number
    sql: ${TABLE}."USERS_INVITED_CONTRACTOR" ;;
    hidden:  yes
  }

  dimension: users_payment_details {
    type: number
    sql: ${TABLE}."USERS_PAYMENT_DETAILS" ;;
    hidden:  yes
  }

  dimension: users_reviewed {
    type: number
    sql: ${TABLE}."USERS_REVIEWED" ;;
    hidden:  yes
  }

  dimension: users_submit_invitation {
    type: number
    sql: ${TABLE}."USERS_SUBMIT_INVITATION" ;;
    hidden:  yes
  }

  measure: number_users_agreed_sign {
    type: sum
    precision: 2
    sql: ${users_agreed} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of users agreed and signed a contract"
  }

  measure: number_users_reviewed_sign {
    type: sum
    precision: 2
    sql: ${users_reviewed} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of users clicked review & sign button"
  }

  measure: number_users_invited_contractor {
    type: sum
    precision: 2
    sql: ${users_invited_contractor} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of clients clicked the Invite Contractor button"
  }

  measure: number_users_submit_invitation {
    type: sum
    precision: 2
    sql: ${users_submit_invitation} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of clients sent the invitation to contractor for sign"
  }

  measure: number_users_general_info {
    type: sum
    precision: 2
    sql: ${users_general_info} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of users clicked next in general info stage"
  }

  measure: number_users_payment_details {
    type: sum
    precision: 2
    sql: ${users_payment_details} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of users clicked next in payment details stage"
  }

  measure: number_users_define_dates {
    type: sum
    precision: 2
    sql: ${users_define_dates} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of users clicked next in define dates stage"
  }

  measure: number_users_benefits {
    type: sum
    precision: 2
    sql: ${users_benefits} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of users clicked next in benefits and extras stage"
  }

  measure: number_users_started_creating {
    type: sum
    precision: 2
    sql: ${users_started_creating} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of users started creating a contract"
  }

  measure: number_users_created_contract {
    type: sum
    precision: 2

    sql: ${users_create_contract} ;;
    drill_fields: [date_x_date, action_type]
    description: "Number of users completed the process and clicked the create a contract button"
  }


  measure: creation_to_general_info {
    type: number
    value_format: "0.0%"
    sql: ${number_users_general_info}/NULLIF(${number_users_started_creating},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }
  measure: general_info_to_payment_details {
    type: number
    value_format: "0.0%"
    sql: ${number_users_payment_details}/NULLIF(${number_users_general_info},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }
  measure: payment_details_to_define_dates {
    type: number
    value_format: "0.0%"
    sql: ${number_users_define_dates}/NULLIF(${number_users_payment_details},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }
  measure: define_dates_to_benefits {
    type: number
    value_format: "0.0%"
    sql: ${number_users_benefits}/NULLIF(${number_users_define_dates},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }

  measure: payment_details_to_benefits {
    type: number
    value_format: "0.0%"
    sql: ${number_users_benefits}/NULLIF(${number_users_payment_details},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }

  measure: benefits_to_completion {
    type: number
    value_format: "0.0%"
    sql: ${number_users_created_contract}/NULLIF(${number_users_benefits},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }


  measure: total_completion_rate {
    type: number
    value_format: "0.0%"
    sql:${number_users_created_contract}/NULLIF(${number_users_started_creating},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }

  measure: review_to_agree {
    type: number
    value_format: "0.0%"
    sql:${number_users_agreed_sign}/NULLIF(${number_users_reviewed_sign},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }
  measure: agree_to_invite {
    type: number
    value_format: "0.0%"
    sql: ${number_users_invited_contractor}/NULLIF(${number_users_agreed_sign},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }

  measure: invite_to_submit_sign {
    type: number
    value_format: "0.0%"
    sql:${number_users_submit_invitation}/NULLIF(${number_users_invited_contractor},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }

  measure: total_signed_rate_client {
    type: number
    value_format: "0.0%"
    sql: ${number_users_submit_invitation}/NULLIF(${number_users_reviewed_sign},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }

  measure: total_signed_rate_contractor {
    type: number
    value_format: "0.0%"
    sql: ${number_users_agreed_sign}/NULLIF(${number_users_reviewed_sign},0);;
    drill_fields: [date_x_week, date_x_date, action_type]
    description: ""
  }

  measure: count {
    type: count
    drill_fields: [date_x_date, action_type]
  }
}
