view: non_paid_camp_stats {
  sql_table_name: "DBT_MARKETING"."NON_PAID_CAMP_RAW_STATS"
    ;;

    dimension_group: session_date {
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

    dimension: domain {
      type: string
      sql: ${TABLE}."DOMAIN" ;;
    }

    dimension: country {
      type: string
      sql: ${TABLE}."COUNTRY" ;;
    }

    dimension: destination_url {
      type: string
      sql: ${TABLE}."DESTINATION_URL" ;;
    }

    dimension: channel {
      type: string
      sql: ${TABLE}."CHANNEL" ;;
    }

    dimension: source {
      type: string
      sql: ${TABLE}."SOURCE" ;;
    }

    dimension: medium {
      type: string
      sql: ${TABLE}."MEDIUM" ;;
    }

    dimension: campaign {
      type: string
      sql: ${TABLE}."CAMPAIGN" ;;
    }

    dimension: d_session {
      type: number
      hidden:  yes
      sql: ${TABLE}."SESSION_COUNT" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: session {
      type: sum
      sql: ${d_session} ;;
      drill_fields: []
    }
  }