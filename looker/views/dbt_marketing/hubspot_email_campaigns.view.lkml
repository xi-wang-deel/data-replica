view: hubspot_email_campaigns {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_marketing.hubspot_email_campaigns
    -- if prod -- analytics.dbt_marketing.hubspot_email_campaigns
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

    dimension: name {
      type: string
      sql: ${TABLE}."NAME" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: sent {
      type: sum
      sql: ${TABLE}."SENT" ;;
      drill_fields: []
    }

    measure: delivered {
      type: sum
      sql: ${TABLE}."DELIVERED" ;;
      drill_fields: []
    }

    measure: open {
      type: sum
      sql: ${TABLE}."OPEN" ;;
      drill_fields: []
    }

    measure: click {
      type: sum
      sql: ${TABLE}."CLICK" ;;
      drill_fields: []
    }

    measure: session {
      type: sum
      sql: ${TABLE}."SESSION" ;;
      drill_fields: []
    }

    measure: visitor {
      type: sum
      sql: ${TABLE}."VISITOR" ;;
      drill_fields: []
    }

    measure: demo_booked {
      type: sum
      sql: ${TABLE}."DEMO_BOOKED" ;;
      drill_fields: []
    }
  }
