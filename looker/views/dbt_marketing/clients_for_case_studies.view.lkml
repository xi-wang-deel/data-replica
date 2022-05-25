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

    dimension: d_shield_revenue {
      type: number
      hidden:  yes
      sql: ${TABLE}."SHIELD_REVENUE" ;;
    }

    dimension: d_premium_revenue {
      type: number
      hidden:  yes
      sql: ${TABLE}."PREMIUM_REVENUE" ;;
    }

    dimension: d_equipment_revenue {
      type: number
      hidden:  yes
      sql: ${TABLE}."EQUIPMENT_REVENUE" ;;
    }

    dimension: d_active_eor {
      type: number
      hidden:  yes
      sql: ${TABLE}."ACTIVE_EOR" ;;
    }

    dimension: d_active_individual_contractor {
      type: number
      hidden:  yes
      sql: ${TABLE}."ACTIVE_INDIVIDUAL_CONTRACTOR" ;;
    }

    dimension: d_crypto_invoice_issued {
      type: number
      hidden:  yes
      sql: ${TABLE}."CRYPTO_INVOICE_ISSUED" ;;
    }

    dimension: d_dpa_issued {
      type: number
      hidden:  yes
      sql: ${TABLE}."DPA_ISSUED" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: shield_revenue {
      type: sum
      sql: ${d_shield_revenue} ;;
      drill_fields: []
    }

    measure: premium_revenue {
      type: sum
      sql: ${d_premium_revenue} ;;
      drill_fields: []
    }

    measure: equipment_revenue {
      type: sum
      sql: ${d_equipment_revenue} ;;
      drill_fields: []
    }

    measure: active_eor {
      type: sum
      sql: ${d_active_eor} ;;
      drill_fields: []
    }

    measure: active_individual_contractor {
      type: sum
      sql: ${d_active_individual_contractor} ;;
      drill_fields: []
    }

    measure: crypto_invoice_issued {
      type: sum
      sql: ${d_crypto_invoice_issued} ;;
      drill_fields: []
    }

    measure: dpa_issued {
      type: sum
      sql: ${d_dpa_issued} ;;
      drill_fields: []
    }
  }