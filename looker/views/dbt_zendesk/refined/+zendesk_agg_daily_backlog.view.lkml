include: "/looker/views/dbt_zendesk/base/zendesk_agg_daily_backlog.view.lkml"
view: +zendesk_agg_daily_backlog {



##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/24;;
## Description:' 'Zendesk Aggregated Daily Backlog Extended model;;

#}

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [calendar_date_date, ticket_link,group_assigned, group_assigned_category, assigned_agent, days_since_created, tpt_sla_breached]
  }


#}

##################
#---PARAMETERS---#
##################

#{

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
          WHEN {% parameter count_type %} = 'All dates' THEN to_char(${calendar_date_date})
          WHEN {% parameter count_type %} = 'End of the week' THEN to_char(${calendar_date_week})
          WHEN {% parameter count_type %} = 'End of the month' THEN to_char(${calendar_date_month})
          END ;;
    description: "Dynamic timeframe allowing date agregation in filters - Calendar Date."
  }

  parameter: count_type {
    label: "Type of active Backlog count"
    type: string
    description:  "
    - End of the week: Backlog active at the end of previous day of current week and last day of prior weeks
    - End of the month: Backlog active at the end of previous day of current month and last day of prior months
    - All dates: Backlog active at any point in time - please use it with dimension active_date_date"

    default_value: "All dates"
    #allowed_value: {value: "Currently active"}
    #allowed_value: {value: "Current Day - MTD"}
    allowed_value: {value: "End of the week"}
    allowed_value: {value: "End of the month"}
    allowed_value: {value: "All dates"}
    #allowed_value: {value: "1"}
    #allowed_value: {value: "2"}
    #allowed_value: {value: "3"}
    #allowed_value: {value: "4"}
    #allowed_value: {value: "5"}
    #allowed_value: {value: "6"}
    #allowed_value: {value: "7"}
    #allowed_value: {value: "8"}
    #allowed_value: {value: "9"}
    #allowed_value: {value: "10"}
    #allowed_value: {value: "11"}
    #allowed_value: {value: "12"}
    #allowed_value: {value: "13"}
    #allowed_value: {value: "14"}
    #allowed_value: {value: "15"}
    #allowed_value: {value: "16"}
    #allowed_value: {value: "17"}
    #allowed_value: {value: "18"}
    #allowed_value: {value: "19"}
    #allowed_value: {value: "20"}
    #allowed_value: {value: "21"}
    #allowed_value: {value: "22"}
    #allowed_value: {value: "23"}
    #allowed_value: {value: "24"}
    #allowed_value: {value: "25"}
    #allowed_value: {value: "26"}
    #allowed_value: {value: "27"}
    #allowed_value: {value: "28"}
    #allowed_value: {value: "29"}
    #allowed_value: {value: "30"}
    #allowed_value: {value: "31"}

  }
#}

##################
#---DIMENSIONS---#
##################

#{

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

  dimension: count_older_than_21_days {
    type: number
    sql: iff(${older_than_21_days} >= 21, 1,0) ;;
    description: "Flags if ticket is older than 21 days"
  }

  dimension: older_than_14_days {
    type: yesno
    sql: ${days_since_created} >= 14 ;;
    description: "Flags if ticket is older than 14 days"
  }

  dimension: count_older_than_14_days {
    type: number
    sql: iff(${older_than_14_days} >= 14, 1,0) ;;
    description: "Flags if ticket is older than 14 days"
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    sql: case
            when ${calendar_date_date} = last_day(${calendar_date_date}::date) and date_trunc('month', ${calendar_date_date}::date) != date_trunc('month', current_date()) then true
            when ${calendar_date_date} = dateadd(day, -1, current_date()) then true
            else false
        end ;;
  }

  dimension: is_week_last_day_or_now {
    type: yesno
    sql:  case
            when date_part( dayofweek,d_date::date) = 0 and date_trunc('week', d_date::date) != date_trunc('week', current_date()) then true
               when d_date = dateadd(day, -1, current_date()) then true
               else false
          end ;;
  }

#}


##################
#---MEASURES---  #
##################

#{

  measure: count {
    label: "Count Active Backlog"
    type: sum
    description: "Count active backlog at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Backlog active at the end of previous day
    - Current Day - MTD: Backlog active at the end of previous day and corresponding days of prior months
    - End of the week: Backlog active at the end of previous day of current week and last day of prior weeks
    - End of the month: Backlog active at the end of previous day of current month and last day of prior months
    - All dates: Backlog active at any point in time - please use it with dimension active_date_date"
    sql: CASE
      WHEN
      {% parameter count_type %} = 'Current Day - MTD' and
      case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
      end
      THEN ${count_active}
            WHEN
      {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'All dates'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '31' and
      case when 31 = ${date_day_number} then 31 = ${date_day_number}
      when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
      when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
      when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '30' and
      case when 30 = ${date_day_number} then 30 = ${date_day_number}
      when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
      when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '29' and
      case when 29 = ${date_day_number} then 29 = ${date_day_number}
      when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = ${date_day_number}::text
      THEN ${count_active}
      END ;;
    filters: [is_backlog: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_created {
    label: "Count Created"
    type: sum
    description: "Count Created at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Created  at the end of previous day
    - Current Day - MTD: Created  at the end of previous day and corresponding days of prior months
    - End of the week: Created  at the end of previous day of current week and last day of prior weeks
    - End of the month: Created  at the end of previous day of current month and last day of prior months
    - All dates: Created  at any point in time - please use it with dimension active_date_date"
    sql: CASE
      WHEN
      {% parameter count_type %} = 'Current Day - MTD' and
      case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
      end
      THEN ${count_active}
            WHEN
      {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'All dates'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '31' and
      case when 31 = ${date_day_number} then 31 = ${date_day_number}
      when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
      when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
      when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '30' and
      case when 30 = ${date_day_number} then 30 = ${date_day_number}
      when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
      when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '29' and
      case when 29 = ${date_day_number} then 29 = ${date_day_number}
      when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = ${date_day_number}::text
      THEN ${count_active}
      END ;;
    filters: [is_created: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_reopened {
    label: "Count Reopened"
    type: sum
    description: "Count Reopened at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Reopened at the end of previous day
    - Current Day - MTD: Reopened at the end of previous day and corresponding days of prior months
    - End of the week: Reopened at the end of previous day of current week and last day of prior weeks
    - End of the month: Reopened at the end of previous day of current month and last day of prior months
    - All dates: Reopened at any point in time - please use it with dimension active_date_date"
    sql: CASE
      WHEN
      {% parameter count_type %} = 'Current Day - MTD' and
      case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
      end
      THEN ${count_active}
            WHEN
      {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'All dates'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '31' and
      case when 31 = ${date_day_number} then 31 = ${date_day_number}
      when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
      when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
      when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '30' and
      case when 30 = ${date_day_number} then 30 = ${date_day_number}
      when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
      when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '29' and
      case when 29 = ${date_day_number} then 29 = ${date_day_number}
      when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = ${date_day_number}::text
      THEN ${count_active}
      END ;;
    filters: [is_reopened: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_solved {
    label: "Count Solved"
    type: sum
    description: "Count Solved at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Solved at the end of previous day
    - Current Day - MTD: Solved at the end of previous day and corresponding days of prior months
    - End of the week: Solved at the end of previous day of current week and last day of prior weeks
    - End of the month: Solved at the end of previous day of current month and last day of prior months
    - All dates: Solved at any point in time - please use it with dimension active_date_date"
    sql: CASE
      WHEN
      {% parameter count_type %} = 'Current Day - MTD' and
      case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
      when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
      end
      THEN ${count_active}
            WHEN
      {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = 'All dates'
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '31' and
      case when 31 = ${date_day_number} then 31 = ${date_day_number}
      when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
      when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
      when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '30' and
      case when 30 = ${date_day_number} then 30 = ${date_day_number}
      when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
      when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = '29' and
      case when 29 = ${date_day_number} then 29 = ${date_day_number}
      when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
      end
      THEN ${count_active}
      WHEN
      {% parameter count_type %} = ${date_day_number}::text
      THEN ${count_active}
      END ;;
    filters: [is_solved: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_tpt_breached {
    label: "Count TPT Breached"
    type: sum
    description: "Count active backlog with TPT breached at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Backlog active with TPT breached at the end of previous day
    - Current Day - MTD: Backlog active with TPT breached at the end of previous day and corresponding days of prior months
    - End of the week: Backlog active with TPT breached at the end of previous day of current week and last day of prior weeks
    - End of the month: Backlog active with TPT breached at the end of previous day of current month and last day of prior months
    - All dates: Backlog active with TPT breached at any point in time - please use it with dimension active_date_date"
    sql: CASE
              WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
              case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
              end
              THEN ${is_tpt_sla_breached}
                    WHEN
              {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
              THEN ${is_tpt_sla_breached}
              WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${is_tpt_sla_breached}
              WHEN
              {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
              THEN ${is_tpt_sla_breached}
              WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${is_tpt_sla_breached}
              WHEN
              {% parameter count_type %} = '31' and
              case when 31 = ${date_day_number} then 31 = ${date_day_number}
              when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
              when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
              when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
              end
              THEN ${is_tpt_sla_breached}
              WHEN
              {% parameter count_type %} = '30' and
              case when 30 = ${date_day_number} then 30 = ${date_day_number}
              when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
              when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
              end
              THEN ${is_tpt_sla_breached}
              WHEN
              {% parameter count_type %} = '29' and
              case when 29 = ${date_day_number} then 29 = ${date_day_number}
              when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
              end
              THEN ${is_tpt_sla_breached}
              WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${is_tpt_sla_breached}
              END ;;
    filters: [tpt_sla_breached: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_older_21_days {
    label: "Count Older 21 days"
    type: sum
    description: "Count active backlog older than 21 days at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Backlog active older than 21 days at the end of previous day
    - Current Day - MTD: Backlog active older than 21 days at the end of previous day and corresponding days of prior months
    - End of the week: Backlog active older than 21 days at the end of previous day of current week and last day of prior weeks
    - End of the month: Backlog active older than 21 days at the end of previous day of current month and last day of prior months
    - All dates: Backlog active older than 21 days at any point in time - please use it with dimension active_date_date"
    sql: CASE
              WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
              case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
              end
              THEN ${count_older_than_21_days}
                    WHEN
              {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
              THEN ${count_older_than_21_days}
              WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${count_older_than_21_days}
              WHEN
              {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
              THEN ${count_older_than_21_days}
              WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${count_older_than_21_days}
              WHEN
              {% parameter count_type %} = '31' and
              case when 31 = ${date_day_number} then 31 = ${date_day_number}
              when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
              when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
              when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
              end
              THEN ${count_older_than_21_days}
              WHEN
              {% parameter count_type %} = '30' and
              case when 30 = ${date_day_number} then 30 = ${date_day_number}
              when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
              when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
              end
              THEN ${count_older_than_21_days}
              WHEN
              {% parameter count_type %} = '29' and
              case when 29 = ${date_day_number} then 29 = ${date_day_number}
              when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
              end
              THEN ${count_older_than_21_days}
              WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${count_older_than_21_days}
              END ;;
    filters: [older_than_21_days: "Yes"]
    drill_fields: [detail*]
  }

  measure: count_older_14_days {
    label: "Count Older 14 days"
    type: sum
    description: "Count active backlog older than 14 days at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Backlog active older than 14 days at the end of previous day
    - Current Day - MTD: Backlog active older than 14 days at the end of previous day and corresponding days of prior months
    - End of the week: Backlog active older than 14 days at the end of previous day of current week and last day of prior weeks
    - End of the month: Backlog active older than 14 days at the end of previous day of current month and last day of prior months
    - All dates: Backlog active older than 14 days at any point in time - please use it with dimension active_date_date"
    sql: CASE
              WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
              case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
              end
              THEN ${count_older_than_14_days}
                    WHEN
              {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
              THEN ${count_older_than_14_days}
              WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${count_older_than_14_days}
              WHEN
              {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
              THEN ${count_older_than_14_days}
              WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${count_older_than_14_days}
              WHEN
              {% parameter count_type %} = '31' and
              case when 31 = ${date_day_number} then 31 = ${date_day_number}
              when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
              when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
              when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
              end
              THEN ${count_older_than_14_days}
              WHEN
              {% parameter count_type %} = '30' and
              case when 30 = ${date_day_number} then 30 = ${date_day_number}
              when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
              when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
              end
              THEN ${count_older_than_14_days}
              WHEN
              {% parameter count_type %} = '29' and
              case when 29 = ${date_day_number} then 29 = ${date_day_number}
              when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
              end
              THEN ${count_older_than_14_days}
              WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${count_older_than_14_days}
              END ;;
    filters: [older_than_14_days: "Yes"]
    drill_fields: [detail*]
  }

 #}

   }
