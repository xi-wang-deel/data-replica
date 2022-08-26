view: clients_for_case_studies {
  sql_table_name: "DBT_MARKETING"."CLIENTS_FOR_CASE_STUDIES"
    ;;

    dimension_group: day {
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
      sql: ${TABLE}."DAY" ;;
    }

    dimension_group: first_payment_date {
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
      sql: ${TABLE}."FIRST_PAYMENT_DATE" ;;
    }

    dimension: name {
      type: string
      sql: ${TABLE}."NAME" ;;
    }

    dimension: account_owner {
      type: string
      sql: ${TABLE}."ACCOUNT_OWNER" ;;
    }

    dimension: company_size_segment {
      type: string
      sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
    }

    dimension: billing_country_code {
      type: string
      sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
    }

    dimension: main_value {
      type: string
      sql: ${TABLE}."MAIN_VALUE" ;;
    }

    dimension: main_pain_point {
      type: string
      sql: ${TABLE}."MAIN_PAIN_POINT" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: shield_revenue {
      type: sum
      sql: ${TABLE}."SHIELD_REVENUE" ;;
      drill_fields: []
    }

    measure: premium_revenue {
      type: sum
      sql: ${TABLE}."PREMIUM_REVENUE" ;;
      drill_fields: []
    }

    measure: equipment_revenue {
      type: sum
      sql: ${TABLE}."EQUIPMENT_REVENUE" ;;
      drill_fields: []
    }

    measure: active_eor {
      type: sum
      sql: ${TABLE}."ACTIVE_EOR" ;;
      drill_fields: []
    }

    measure: active_individual_contractor {
      type: sum
      sql: ${TABLE}."ACTIVE_INDIVIDUAL_CONTRACTOR" ;;
      drill_fields: []
    }

    measure: crypto_invoice_issued {
      type: sum
      sql: ${TABLE}."CRYPTO_INVOICE_ISSUED" ;;
      drill_fields: []
    }

    measure: dpa_issued {
      type: sum
      sql: ${TABLE}."DPA_ISSUED" ;;
      drill_fields: []
    }
  }