view: hubspot_email_campaigns {
  sql_table_name: "DBT_MARKETING"."HUBSPOT_EMAIL_CAMPAIGNS"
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

    dimension: d_sent {
      type: number
      hidden:  yes
      sql: ${TABLE}."SENT" ;;
    }

    dimension: d_delivered {
      type: number
      hidden:  yes
      sql: ${TABLE}."DELIVERED" ;;
    }

    dimension: d_open {
      type: number
      hidden:  yes
      sql: ${TABLE}."OPEN" ;;
    }

    dimension: d_click {
      type: number
      hidden:  yes
      sql: ${TABLE}."CLICK" ;;
    }

    dimension: d_session {
      type: number
      hidden:  yes
      sql: ${TABLE}."SESSION" ;;
    }

    dimension: d_visitor {
      type: number
      hidden:  yes
      sql: ${TABLE}."VISITOR" ;;
    }

    dimension: d_demo_booked {
      type: number
      hidden:  yes
      sql: ${TABLE}."DEMO_BOOKED" ;;
    }

    ################
    #---MEASURES---#
    ################

    measure: sent {
      type: sum
      sql: ${d_sent} ;;
      drill_fields: []
    }

    measure: delivered {
      type: sum
      sql: ${d_delivered} ;;
      drill_fields: []
    }

    measure: open {
      type: sum
      sql: ${d_open} ;;
      drill_fields: []
    }

    measure: click {
      type: sum
      sql: ${d_click} ;;
      drill_fields: []
    }

    measure: session {
      type: sum
      sql: ${d_session} ;;
      drill_fields: []
    }

    measure: visitor {
      type: sum
      sql: ${d_visitor} ;;
      drill_fields: []
    }

    measure: demo_booked {
      type: sum
      sql: ${d_demo_booked} ;;
      drill_fields: []
    }
  }