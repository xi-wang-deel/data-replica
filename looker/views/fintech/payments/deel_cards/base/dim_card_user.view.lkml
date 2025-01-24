view: dim_card_user {
  sql_table_name:
    -- if dev -- dev_analytics.deel_cards.dim_card_user
    -- if prod -- analytics.deel_cards.dim_card_user
    ;;

  dimension: billing_address_id {
    type: number
    sql: ${TABLE}."BILLING_ADDRESS_ID" ;;
  }

  dimension: card_user_id {
    type: number
    sql: ${TABLE}."CARD_USER_ID" ;;
  }

  dimension: contractor_id {
    type: string
    sql: ${TABLE}."CONTRACTOR_ID" ;;
  }

  dimension: admin_user_link {
    type: string
    sql: concat('https://admin.deel.network/users/', ${contractor_id});;
    link: {
      label: "Go to admin dashboard"
      url: "{{ value }}"
    }
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: date_of_birth {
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
    sql: CAST(${TABLE}."DATE_OF_BIRTH" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: tnc_accepted_at {
    type: time
    description: "Time when the Card Terms and Contitions were accepted"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."TNC_ACCEPTED_AT" ;;
  }



  dimension: has_accepted_tnc {
    label: "Has Accepted T&C"
    type: yesno
    description: "True if user has accepted Deel Card Terms and Conditions"
    sql: ${tnc_accepted_at_date} is not null ;;
  }

  dimension: delivery_address_id {
    type: number
    sql: ${TABLE}."DELIVERY_ADDRESS_ID" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }

  dimension: integrations {
    type: string
    sql: ${TABLE}."INTEGRATIONS" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: is_verified {
    type: yesno
    sql: ${TABLE}."IS_VERIFIED" ;;
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }

  dimension: mobile {
    type: string
    sql: ${TABLE}."MOBILE" ;;
  }

  dimension: nationality {
    type: string
    sql: ${TABLE}."NATIONALITY" ;;
  }

  dimension: service_id {
    type: number
    sql: ${TABLE}."SERVICE_ID" ;;
  }

  dimension: compliance_status {
    type: string
    sql: ${TABLE}."COMPLIANCE_STATUS" ;;
  }

  dimension: customer_hash_id {
    type: string
    sql: ${TABLE}."CUSTOMER_HASH_ID" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: [last_name, first_name]
  }
}
