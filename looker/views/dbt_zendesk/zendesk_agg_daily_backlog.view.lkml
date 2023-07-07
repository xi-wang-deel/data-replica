view: zendesk_agg_daily_backlog {
    view_label: "Zendesk Aggregated Daily Backlog"
    sql_table_name: dbt_zendesk_support.zendesk_support_deel__agg_daily_backlog ;;

######### DIMENSIONS #############

    dimension: key {
      group_label: "PK"
      hidden: yes
      primary_key: yes
      type: number
      sql: ${TABLE}.key ;;
      description: "Primary Key"
    }

    dimension: ticket_id {
      type: number
      sql: ${TABLE}.ticket_id ;;
      description: "Ticket ID"
    }

    dimension: ticket_link {
    type: string
    sql: ${ticket_id}  ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
  }

    dimension: assigned_agent_id {
      group_label: "Agent"
      type: number
      hidden: yes
      sql: ${TABLE}.assigned_agent_id ;;
      description: "Agent assigned to the Ticket at EOD"
    }

    dimension_group: calendar_date {
      type: time
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month
      ]
      sql: ${TABLE}.d_date ;;
      description: "Calendar Date of the Aggregation"
    }

    dimension: status {
      type: string
      sql: ${TABLE}.status ;;
      description: "Status of the ticket at EOD. Allowed values are new, open, hold or pending"
    }

    dimension: group_assigned {
      type: string
      sql: ${TABLE}.group_assigned ;;
      description: "Group Assigned to the ticket at EOD"
    }

  dimension: group_assigned_category {
    type: string
    sql: ${TABLE}.group_assigned_category ;;
    description: "Category (L1,L2, etc) of Group Assigned to the ticket at EOD"
  }

    dimension: assigned_agent {
      group_label: "Agent"
      type: string
      sql: ${TABLE}.assigned_agent ;;
      description: "Agent assigned to the ticket at EOD"
    }

    dimension: days_since_created {
      type: number
      sql: ${TABLE}.days_since_created ;;
      description: "Days since ticket has been created"
    }

  dimension: is_tpt_sla_breached {
    type: number
    hidden: yes
    sql: ${TABLE}.is_tpt_sla_breached ;;
    description: "Flags if TPT SLA has been breached"
  }


######### CUSTOM DIMENSIONS #############

    dimension: tpt_sla_breached {
      label: "TPT SLA Breached"
      type: yesno
      sql: ${is_tpt_sla_breached} = 1 ;;
      description: "Flags if ticket is TPT SLA has been breached"
    }

  dimension: older_than_21_days {
    type: yesno
    sql: ${days_since_created} >= 21 ;;
    description: "Flags if ticket is older than 21 days"
  }

######### MEASURES #############

    measure: count {
      type: count
      drill_fields: [detail*]
    }

    measure: count_tpt_breached {
      label: "Count TPT Breached"
      type: count
      filters: [tpt_sla_breached: "Yes"]
      drill_fields: [detail*]
      description: "Count of Backlog with TPT breached"
    }

  measure: count_older_21_days {
    label: "Count Older 21 days"
    type: count
    filters: [older_than_21_days: "Yes"]
    drill_fields: [detail*]
    description: "Count of Backlog older than 21 days"
  }


######### SETS #############
    set: detail {
      fields: [calendar_date_date, ticket_link,group_assigned, group_assigned_category, assigned_agent, days_since_created, tpt_sla_breached]
    }


    ######### Others #############

    parameter: timeframe_picker {
      label: "Date Aggregation"
      type: string
      allowed_value: { value: "Date" }
      allowed_value: { value: "Week" }
      allowed_value: { value: "Month" }
      allowed_value: { value: "Quarter" }
      default_value: "Date"
    }

    dimension: dynamic_timeframe_date {
      type: string
      sql:
          CASE
          WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${calendar_date_date})
          WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${calendar_date_week})
          WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${calendar_date_month})
          WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${calendar_date_quarter})
          END ;;
      description: "Dynamic timeframe allowing date agregation in filters - Calendar Date."
    }


  }
