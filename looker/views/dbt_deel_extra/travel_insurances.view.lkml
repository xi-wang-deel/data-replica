view: travel_insurances {
   sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.travel_insurances
    -- if prod -- analytics.dbt_deel_extra.travel_insurances
    ;;

    drill_fields: [id]

    dimension: id {
      label: "Travel Insurance ID"
      primary_key: yes
      type: number
      sql: ${TABLE}."TRAVEL_INSURANCE_ID" ;;
    }

    dimension: public_id {
      type: number
      sql: ${TABLE}."PUBLIC_ID" ;;
    }


    dimension: hris_profile_id {
      type: number
      sql: ${TABLE}."HRIS_PROFILE_ID" ;;
    }

    dimension: contract_id {
      type: number
      sql: ${TABLE}."CONTRACT_ID" ;;
    }

    dimension: pricing_plan {
      type: string
      sql: ${TABLE}."PRICING_PLAN" ;;
    }

    dimension: status {
      type: string
      sql: ${TABLE}."STATUS" ;;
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
      sql: ${TABLE}."CREATED_AT";;
    }

    dimension_group: cancelled_at {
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
      sql: ${TABLE}."CANCELLED_AT";;
    }

    dimension_group: next_invoicing_date {
      type: time
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."NEXT_INVOICING_DATE";;
    }

    dimension_group: activated_at {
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
      sql: ${TABLE}."ACTIVATED_AT";;
    }

    measure: count_travel_insurances {
      label: "Count Travel Insurance IDs"
      type: count_distinct
      sql: ${TABLE}."TRAVEL_INSURANCE_ID" ;;
      drill_fields: [id]
    }

    measure: count_distinct_contracts {
      type: count_distinct
      sql: ${TABLE}."CONTRACT_ID";;
      drill_fields: [contract_id]
    }

  }
