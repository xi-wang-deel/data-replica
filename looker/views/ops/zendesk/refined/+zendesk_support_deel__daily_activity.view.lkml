include: "../base/zendesk_support_deel__daily_activity.view.lkml"
view: +zendesk_support_deel__daily_activity {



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
    fields: [calendar_date_date, ticket_link, group_assigned, group_assigned_category, assigned_agent, days_since_created]
  }

  set: falcon_flag_detail {
    fields: [calendar_date_date, ticket_link, assigned_agent, frt_falcon_flags, nrt_falcon_flags, tpt_falcon_flags]
  }

  set: escalation_detail {
    fields: [calendar_date_date, ticket_link, assigned_agent, group_assigned_category, escalations_to_zd, escalations_to_jira, incorrect_escalations_to_zd, incorrect_escalations_to_jira]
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

  dimension: calendar_date_plus_one {
    hidden: yes
    type: date
    sql: DATEADD(day, 1, ${calendar_date_date}) ;;
    description: "Calendar date plus One Day for explore link filter"
  }

  dimension: is_older_than_30_days {
    hidden: yes
    type: yesno
    sql: ${days_since_created} >= 30 ;;
    description: "Flags if ticket is older than 30 days"
  }

  dimension: count_older_than_30_days {
    hidden: yes
    type: number
    sql: iff(${is_older_than_30_days} >= 30, 1,0) ;;
    description: "Flags if ticket is older than 30 days"
  }

  dimension: is_older_than_21_days {
    hidden: yes
    type: yesno
    sql: ${days_since_created} >= 21 ;;
    description: "Flags if ticket is older than 21 days"
  }

  dimension: count_older_than_21_days {
    hidden: yes
    type: number
    sql: iff(${is_older_than_21_days} >= 21, 1,0) ;;
    description: "Flags if ticket is older than 21 days"
  }

  dimension: is_older_than_14_days {
    hidden: yes
    type: yesno
    sql: ${days_since_created} >= 14 ;;
    description: "Flags if ticket is older than 14 days"
  }

  dimension: count_older_than_14_days {
    hidden: yes
    type: number
    sql: iff(${is_older_than_14_days} >= 14, 1,0) ;;
    description: "Flags if ticket is older than 14 days"
  }

  dimension: is_older_than_7_days_and_not_escalated {
    hidden: yes
    type: yesno
    sql: ${days_since_created} >= 7 and ${days_since_first_escalated} is null ;;
    description: "Flags if ticket is older than 7 days and not escalated"
  }

  dimension: count_older_than_7_days_and_not_escalated {
    hidden: yes
    type: number
    sql: iff(${is_older_than_7_days_and_not_escalated} = 'Yes', 1,0) ;;
    description: "Flags if ticket is older than 7 days and not escalated"
  }

  dimension: is_handled_by_3plus_assignees {
    hidden: yes
    type: yesno
    sql: ${total_distinct_assignees_to_date} >= 3 ;;
    description: "Flags if ticket has had 3+ assignees up to the current point in time"
  }

  dimension: count_handled_by_3plus_assignees {
    hidden: yes
    type: number
    sql: iff(${is_handled_by_3plus_assignees} = 'Yes', 1,0) ;;
    description: "Flags if ticket has had 3+ assignees up to the current point in time"
  }

  dimension: is_month_last_day_or_now {
    hidden: yes
    type: yesno
    sql: case
            when ${calendar_date_date} = last_day(${calendar_date_date}::date) and date_trunc('month', ${calendar_date_date}::date) != date_trunc('month', current_date()) then true
            when ${calendar_date_date} = dateadd(day, -1, current_date()) then true
            else false
        end ;;
  }

  dimension: is_week_last_day_or_now {
    hidden: yes
    type: yesno
    sql:  case
            when date_part( dayofweek,d_date::date) = 0 and date_trunc('week', d_date::date) != date_trunc('week', current_date()) then true
               when d_date = dateadd(day, -1, current_date()) then true
               else false
          end ;;
  }

  dimension: frt_falcon_flags {
    label: "FRT Breach Flags"
    type: number
    sql: ${business_days_since_frt_first_breached_and_still_unreplied} + 1 ;;
    group_label: "Falcon Overdues"
    description: "Number of business days since FRT breach has been flagged on this ticket. This is 0 on the day that the FRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
    Over the weekend, the flags are paused and the number does not increase.
    Falcon flags at day 1 and reflags at day 2 onwards."
  }

  dimension: nrt_falcon_flags {
    label: "NRT Breach Flags"
    type: number
    sql: ${business_days_since_nrt_first_breached_and_still_unreplied} + 1 ;;
    group_label: "Falcon Overdues"
    description: "Number of business days since NRT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
    Over the weekend, the flags are paused and the number does not increase.
    Falcon flags at day 1 and reflags at day 2 onwards."
  }

  dimension: tpt_falcon_flags {
    label: "TPT Breach Flags"
    type: number
    sql: ${business_days_since_tpt_first_breached_and_still_unsolved} + 1 ;;
    group_label: "Falcon Overdues"
    description: "Number of business days since TPT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. ticket is solved and not reopened).
    Over the weekend, the flags are paused and the number does not increase.
    Falcon flags at day 1 and reflags at day 2 onwards."
  }

  dimension: has_frt_falcon_flag {
    hidden: yes
    type: yesno
    sql:  ${frt_falcon_flags} >= 1 ;;
  }

  dimension: has_nrt_falcon_flag {
    hidden: yes
    type: yesno
    sql:  ${nrt_falcon_flags} >= 1 ;;
  }

  dimension: has_tpt_falcon_flag {
    hidden: yes
    type: yesno
    sql:  ${tpt_falcon_flags} >= 1 ;;
  }

  dimension: has_first_frt_falcon_flag {
    hidden: yes
    type: yesno
    sql:  ${frt_falcon_flags} = 1 ;;
  }

  dimension: has_first_nrt_falcon_flag {
    hidden: yes
    type: yesno
    sql:  ${nrt_falcon_flags} = 1 ;;
  }

  dimension: has_first_tpt_falcon_flag {
    hidden: yes
    type: yesno
    sql:  ${tpt_falcon_flags} = 1 ;;
  }

  dimension: has_frt_falcon_reflag {
    hidden: yes
    type: yesno
    sql:  ${frt_falcon_flags} > 1 ;;
  }

  dimension: has_nrt_falcon_reflag {
    hidden: yes
    type: yesno
    sql:  ${nrt_falcon_flags} > 1 ;;
  }

  dimension: has_tpt_falcon_reflag {
    hidden: yes
    type: yesno
    sql:  ${tpt_falcon_flags} > 1 ;;
  }

  dimension: has_falcon_flag {
    hidden: yes
    type: yesno
    sql:  ${has_frt_falcon_flag} or
          ${has_nrt_falcon_flag} or
          ${has_tpt_falcon_flag} ;;
  }

  dimension: has_first_falcon_flag {
    hidden: yes
    type: yesno
    sql:  ${has_first_frt_falcon_flag} or
          ${has_first_nrt_falcon_flag} or
          ${has_first_tpt_falcon_flag} ;;
  }

  dimension: has_falcon_reflag {
    hidden: yes
    type: yesno
    sql:  ${has_frt_falcon_reflag} or
          ${has_nrt_falcon_reflag} or
          ${has_tpt_falcon_reflag} ;;
  }

#}


##################
#---MEASURES---  #
##################

#{

  dimension: count_active {
    type: number
    hidden: yes
    sql: 1 ;;
  }

  measure: count {
    label: "Count Active Backlog"
    group_label: "Daily Flow"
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
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_created {
    label: "Count Created"
    group_label: "Daily Flow"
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
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_reopened {
    label: "Count Reopened"
    group_label: "Daily Flow"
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
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_solved {
    label: "Count Solved"
    group_label: "Daily Flow"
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
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_moved_from_another_group_category {
    label: "Count From Another Group Category"
    group_label: "Daily Flow"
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
    filters: [has_been_transferred_from_another_group_category: "Yes"]
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_tpt_breached {
    label: "Count Backlog TPT Breached"
    group_label: "Breached"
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
              THEN 1
                    WHEN
              {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
              THEN 1
              WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN 1
              WHEN
              {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
              THEN 1
              WHEN
              {% parameter count_type %} = 'All dates'
              THEN 1
              WHEN
              {% parameter count_type %} = '31' and
              case when 31 = ${date_day_number} then 31 = ${date_day_number}
              when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
              when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
              when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
              end
              THEN 1
              WHEN
              {% parameter count_type %} = '30' and
              case when 30 = ${date_day_number} then 30 = ${date_day_number}
              when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
              when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
              end
              THEN 1
              WHEN
              {% parameter count_type %} = '29' and
              case when 29 = ${date_day_number} then 29 = ${date_day_number}
              when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
              end
              THEN 1
              WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN 1
              END ;;
    filters: [is_backlog: "Yes", is_tpt_sla_breached: "Yes"]
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_older_21_days {
    label: "Count Backlog Older 21 days"
    group_label: "Backlog Insights"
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
    filters: [is_backlog: "Yes", is_older_than_21_days: "Yes"]
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_older_14_days {
    label: "Count Backlog Older 14 days"
    group_label: "Backlog Insights"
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
    filters: [is_backlog: "Yes", is_older_than_14_days: "Yes"]
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_older_30_days {
    label: "Count Backlog Older 30 days"
    group_label: "Backlog Insights"
    type: sum
    description: "Count active backlog older than 30 days at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Backlog active older than 30 days at the end of previous day
    - Current Day - MTD: Backlog active older than 30 days at the end of previous day and corresponding days of prior months
    - End of the week: Backlog active older than 30 days at the end of previous day of current week and last day of prior weeks
    - End of the month: Backlog active older than 30 days at the end of previous day of current month and last day of prior months
    - All dates: Backlog active older than 30 days at any point in time - please use it with dimension active_date_date"
    sql: CASE
              WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
              case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
              end
              THEN ${count_older_than_30_days}
                    WHEN
              {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
              THEN ${count_older_than_30_days}
              WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${count_older_than_30_days}
              WHEN
              {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
              THEN ${count_older_than_30_days}
              WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${count_older_than_30_days}
              WHEN
              {% parameter count_type %} = '31' and
              case when 31 = ${date_day_number} then 31 = ${date_day_number}
              when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
              when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
              when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
              end
              THEN ${count_older_than_30_days}
              WHEN
              {% parameter count_type %} = '30' and
              case when 30 = ${date_day_number} then 30 = ${date_day_number}
              when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
              when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
              end
              THEN ${count_older_than_30_days}
              WHEN
              {% parameter count_type %} = '29' and
              case when 29 = ${date_day_number} then 29 = ${date_day_number}
              when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
              end
              THEN ${count_older_than_30_days}
              WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${count_older_than_30_days}
              END ;;
    filters: [is_backlog: "Yes", is_older_than_30_days: "Yes"]
    drill_fields: [detail*, is_tpt_sla_breached]
  }

  measure: count_older_7_days_and_not_escalated {
    label: "Count Backlog Older 7 days & Not Escalated"
    group_label: "Backlog Insights"
    type: sum
    description: "Count active backlog older than 7 days & not Escalated at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Backlog active older than 7 days & not Escalated at the end of previous day
    - Current Day - MTD: Backlog active older than 7 days & not Escalated at the end of previous day and corresponding days of prior months
    - End of the week: Backlog active older than 7 days & not Escalated at the end of previous day of current week and last day of prior weeks
    - End of the month: Backlog active older than 7 days & not Escalated at the end of previous day of current month and last day of prior months
    - All dates: Backlog active older than 7 days & not Escalated at any point in time - please use it with dimension active_date_date"
    sql: CASE
              WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
              case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
              end
              THEN ${count_older_than_7_days_and_not_escalated}
                    WHEN
              {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
              THEN ${count_older_than_7_days_and_not_escalated}
              WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${count_older_than_7_days_and_not_escalated}
              WHEN
              {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
              THEN ${count_older_than_7_days_and_not_escalated}
              WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${count_older_than_7_days_and_not_escalated}
              WHEN
              {% parameter count_type %} = '31' and
              case when 31 = ${date_day_number} then 31 = ${date_day_number}
              when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
              when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
              when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
              end
              THEN ${count_older_than_7_days_and_not_escalated}
              WHEN
              {% parameter count_type %} = '30' and
              case when 30 = ${date_day_number} then 30 = ${date_day_number}
              when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
              when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
              end
              THEN ${count_older_than_7_days_and_not_escalated}
              WHEN
              {% parameter count_type %} = '29' and
              case when 29 = ${date_day_number} then 29 = ${date_day_number}
              when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
              end
              THEN ${count_older_than_7_days_and_not_escalated}
              WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${count_older_than_7_days_and_not_escalated}
              END ;;
    filters: [is_backlog: "Yes", is_older_than_7_days_and_not_escalated: "Yes"]
    drill_fields: [detail*, days_since_created]
  }

  measure: count_3plus_assignees {
    label: "Count Backlog Handled by 3+ Assignees"
    group_label: "Backlog Insights"
    type: sum
    description: "Count active backlog having 3+ assignees at the end of selected day, week or month.
    In order to control this measure please use parameter 'count_type':
    - Currently active: Backlog having 3+ assignees at the end of previous day
    - Current Day - MTD: Backlog having 3+ assignees at the end of previous day and corresponding days of prior months
    - End of the week: Backlog having 3+ assignees at the end of previous day of current week and last day of prior weeks
    - End of the month: Backlog having 3+ assignees at the end of previous day of current month and last day of prior months
    - All dates: Backlog active having 3+ assignees at any point in time - please use it with dimension active_date_date"
    sql: CASE
              WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
              case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
              when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
              end
              THEN ${count_handled_by_3plus_assignees}
                    WHEN
              {% parameter count_type %} = 'End of the week' and ${is_week_last_day_or_now} = 'Yes'
              THEN ${count_handled_by_3plus_assignees}
              WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${count_handled_by_3plus_assignees}
              WHEN
              {% parameter count_type %} = 'Currently active' and date_trunc('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${calendar_date_date}
              THEN ${count_handled_by_3plus_assignees}
              WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${count_handled_by_3plus_assignees}
              WHEN
              {% parameter count_type %} = '31' and
              case when 31 = ${date_day_number} then 31 = ${date_day_number}
              when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
              when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
              when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
              end
              THEN ${count_handled_by_3plus_assignees}
              WHEN
              {% parameter count_type %} = '30' and
              case when 30 = ${date_day_number} then 30 = ${date_day_number}
              when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
              when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
              end
              THEN ${count_handled_by_3plus_assignees}
              WHEN
              {% parameter count_type %} = '29' and
              case when 29 = ${date_day_number} then 29 = ${date_day_number}
              when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
              end
              THEN ${count_handled_by_3plus_assignees}
              WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${count_handled_by_3plus_assignees}
              END ;;
    filters: [is_backlog: "Yes", is_handled_by_3plus_assignees: "Yes"]
    drill_fields: [detail*, days_since_created, total_distinct_assignees_to_date]
  }

  measure: count_distinct_tickets_first_falcon_flags {
    label: "Tickets with Any Falcon Flag (first time)"
    description: "Count of distinct tickets with a Falcon flag for the first time (ie. FRT breach, NRT breach)"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_first_falcon_flag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_distinct_tickets_falcon_flags {
    label: "Tickets with Any Falcon Flag"
    description: "Count of distinct tickets with a Falcon flag (can be first time or a reflag)"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_falcon_flag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_distinct_tickets_falcon_reflags {
    label: "Tickets with Any Falcon Reflag"
    description: "Count of distinct tickets with a Falcon reflag (ie. 24 hours still unreplied after FRT breach)"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_falcon_reflag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_distinct_tickets_frt_falcon_flag {
    label: "Tickets with FRT Falcon Flag"
    description: "Count of distinct tickets with an FRT Falcon flag"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_frt_falcon_flag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_distinct_tickets_nrt_falcon_flag {
    label: "Tickets with NRT Falcon Flag"
    description: "Count of distinct tickets with a NRT Falcon flag"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_nrt_falcon_flag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_distinct_tickets_tpt_falcon_flag {
    label: "Tickets with TPT Falcon Flag"
    description: "Count of distinct tickets with a TPT Falcon flag"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_tpt_falcon_flag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_distinct_tickets_frt_falcon_reflag {
    label: "Tickets with FRT Falcon Reflag"
    description: "Count of distinct tickets with an FRT Falcon reflag"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_frt_falcon_reflag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_distinct_tickets_nrt_falcon_reflag {
    label: "Tickets with NRT Falcon Reflag"
    description: "Count of distinct tickets with a NRT Falcon reflag"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_nrt_falcon_reflag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_distinct_tickets_tpt_falcon_reflag {
    label: "Tickets with TPT Falcon Reflag"
    description: "Count of distinct tickets that have been flagged as 5 days unsolved more than once"
    group_label: "Falcon Overdue Distinct Tickets"
    type: count_distinct
    sql: ${ticket_link} ;;
    filters: [has_tpt_falcon_reflag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_frt_falcon_flag {
    label: "Count FRT Falcon Flags"
    description: "Count of all FRT Falcon flags. The same ticket can flag multiple days in a row. Each of the these are counted separately here."
    group_label: "Falcon Overdue Counts"
    type: count_distinct
    sql: ${key} ;;
    filters: [has_frt_falcon_flag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_nrt_falcon_flag {
    label: "Count NRT Falcon Flags"
    description: "Count of all NRT Falcon flags. The same ticket can flag multiple days in a row. Each of the these are counted separately here."
    group_label: "Falcon Overdue Counts"
    type: count_distinct
    sql: ${key} ;;
    filters: [has_nrt_falcon_flag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_tpt_falcon_flag {
    label: "Count TPT Falcon Flags"
    description: "Count of all TPT Falcon flags. The same ticket can flag multiple days in a row. Each of the these are counted separately here."
    group_label: "Falcon Overdue Counts"
    type: count_distinct
    sql: ${key} ;;
    filters: [has_tpt_falcon_flag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_frt_falcon_reflag {
    label: "Count FRT Falcon Reflags"
    description: "Count of all FRT Falcon reflags. The same ticket can flag multiple days in a row. Each of the these are counted separately here."
    group_label: "Falcon Overdue Counts"
    type: count_distinct
    sql: ${key} ;;
    filters: [has_frt_falcon_reflag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_nrt_falcon_reflag {
    label: "Count NRT Falcon Reflags"
    description: "Count of all NRT Falcon reflags. The same ticket can flag multiple days in a row. Each of the these are counted separately here."
    group_label: "Falcon Overdue Counts"
    type: count_distinct
    sql: ${key} ;;
    filters: [has_nrt_falcon_reflag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_tpt_falcon_reflag {
    label: "Count TPT Falcon Reflags"
    description: "Count of all TPT Falcon reflags. The same ticket can flag multiple days in a row. Each of the these are counted separately here."
    group_label: "Falcon Overdue Counts"
    type: count_distinct
    sql: ${key} ;;
    filters: [has_tpt_falcon_reflag: "yes"]
    drill_fields: [falcon_flag_detail*]
  }

  measure: count_falcon_flags {
    label: "Count All Falcon Flags"
    description: "Count of all Falcon flags. The same ticket can flag multiple days in a row, for either FRT, NRT or TPT. Each of the these are counted separately here."
    group_label: "Falcon Overdue Counts"
    type: number
    sql: ${count_frt_falcon_flag} + ${count_nrt_falcon_flag} + ${count_tpt_falcon_flag} ;;
    drill_fields: [falcon_flag_detail*]
  }

  measure: sum_escalations_to_zd {
    label: "Count Escalations to Zendesk"
    description: "Count of all escalations that have been made to Zendesk."
    group_label: "Escalations"
    type: sum
    sql: ${escalations_to_zd} ;;
    drill_fields: [escalation_detail*]
  }

  measure: sum_escalations_to_jira {
    label: "Count Escalations to Jira"
    description: "Count of all escalations that have been made to Jira."
    group_label: "Escalations"
    type: sum
    sql: ${escalations_to_jira} ;;
    drill_fields: [escalation_detail*]
  }

  measure: sum_incorrect_escalations_to_zd {
    label: "Count Incorrect Escalations to Zendesk"
    description: "Count of all incorrect escalations that have been made to Zendesk."
    group_label: "Escalations"
    type: sum
    sql: ${incorrect_escalations_to_zd} ;;
    drill_fields: [escalation_detail*]
  }

  measure: sum_incorrect_escalations_to_jira {
    label: "Count Incorrect Escalations to Jira"
    description: "Count of all incorrect escalations that have been made to Jira."
    group_label: "Escalations"
    type: sum
    sql: ${incorrect_escalations_to_jira} ;;
    drill_fields: [escalation_detail*]
  }

  #}

}
