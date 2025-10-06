view: zendesk_support_deel__daily_activity {
  view_label: "Zendesk Daily Activity"
  sql_table_name:
    -- if dev -- dev_analytics.zendesk.zendesk_support_deel__daily_activity
    -- if prod -- analytics.zendesk.zendesk_support_deel__daily_activity
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/24;;
## Description:' 'Zendesk Aggregated Daily Backlog Base model;;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: key {
      label: "Ticket Day Unique Key"
      group_label: "IDs"
      primary_key: yes
      type: number
      sql: ${TABLE}.key ;;
      description: "Primary Key"
    }

    dimension: ticket_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.ticket_id ;;
      description: "Ticket ID"
    }

    dimension: ticket_link {
      group_label: "IDs"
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
        date,
        week,
        month
      ]
      sql: ${TABLE}.d_date ;;
      description: "Calendar Date of the Aggregation"
    }

    dimension: date_day_number {
      type: number
      hidden: yes
      sql: ${TABLE}.d_day_number ;;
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

    dimension: group_assigned_subcategory {
      type: string
      sql: ${TABLE}.group_assigned_subcategory ;;
      description: "Subcategory of the group assigned to the ticket at EOD"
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

    dimension: days_since_first_escalated {
      type: number
      sql: ${TABLE}.days_since_first_escalated ;;
      description: "Days since ticket was first Escalated"
    }

    dimension: days_since_frt_first_breached_and_still_unreplied {
      label: "Days since FRT breached and still unreplied"
      type: number
      sql: ${TABLE}.days_since_frt_first_breached_and_still_unreplied ;;
      group_label: "Days since breaches"
      hidden: yes
      description: "Number of days since FRT breach has been flagged on this ticket. This is 0 on the day that the FRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer)."
    }

    dimension: days_since_nrt_first_breached_and_still_unreplied {
      label: "Days since NRT breached and still unreplied"
      type: number
      sql: ${TABLE}.days_since_nrt_first_breached_and_still_unreplied ;;
      group_label: "Days since breaches"
      hidden: yes
      description: "Number of days since NRT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer)."
    }

    dimension: days_since_tpt_first_breached_and_still_unsolved {
      label: "Days since TPT breached and still unreplied"
      type: number
      sql: ${TABLE}.days_since_tpt_first_breached_and_still_unsolved ;;
      group_label: "Days since breaches"
      hidden: yes
      description: "Number of days since TPT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. ticket is solved and not reopened)."
    }

    dimension: business_days_since_frt_first_breached_and_still_unreplied {
      label: "Business days since FRT breached and still unreplied"
      type: number
      sql: ${TABLE}.business_days_since_frt_first_breached_and_still_unreplied ;;
      hidden: yes
      group_label: "Business Days since breaches"
      description: "Number of business days since FRT breach has been flagged on this ticket. This is 0 on the day that the FRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
      Over the weekend, the flags are paused and the number does not increase."
    }

    dimension: business_days_since_nrt_first_breached_and_still_unreplied {
      label: "Business days since NRT breached and still unreplied"
      type: number
      sql: ${TABLE}.business_days_since_nrt_first_breached_and_still_unreplied ;;
      hidden: yes
      group_label: "Business Days since breaches"
      description: "Number of business days since NRT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. an agent replies to the customer).
      Over the weekend, the flags are paused and the number does not increase."
    }

    dimension: business_days_since_tpt_first_breached_and_still_unsolved {
      label: "Business days since TPT breached and still unreplied"
      type: number
      sql: ${TABLE}.business_days_since_tpt_first_breached_and_still_unsolved ;;
      hidden: yes
      group_label: "Business Days since breaches"
      description: "Number of business days since TPT breach has been flagged on this ticket. This is 0 on the day that the NRT is breached, then increases by 1 each day until the breach is fulfilled (ie. ticket is solved and not reopened).
      Over the weekend, the flags are paused and the number does not increase."
    }

    dimension: total_distinct_assignees_to_date {
      label: "Count Total Distinct Assignees up to Date"
      hidden: yes
      type: number
      sql: ${TABLE}.total_distinct_assignees_to_date ;;
      description: "Calculates the total number of unique assignees the ticket has had up to the current point in time."
      link: {
        label: "View Distinct Assignees Up to Date"
        url: "/explore/zendesk/tickets?fields=tickets.ticket_link,agent.name&f[zendesk_support_deel__events_history.ticket_id]={{ ticket_id._value }}&f[zendesk_support_deel__events_history.event_started_at_date]=before+{{ calendar_date_plus_one._value }}"
      }
    }

    dimension: is_tpt_breached {
      type: yesno
      hidden: yes
      sql: ${TABLE}.is_tpt_breached;;
      description: "Flags if TPT SLA has been breached"
    }

    dimension: is_created {
      type: yesno
      hidden: yes
      sql: ${TABLE}.is_created ;;
      description: "True if Ticket is created at that point in Time."
    }

    dimension: is_reopened {
      type: yesno
      hidden: yes
      sql: ${TABLE}.is_reopened_today ;;
      description: "True if Ticket is reopened at that point in Time."
    }

    dimension: is_backlog {
      type: yesno
      hidden: yes
      sql: ${TABLE}.is_backlog ;;
      description: "True if Ticket is considered backlog at that point in Time."
    }

    dimension: is_solved {
      type: yesno
      hidden: yes
      sql: ${TABLE}.is_solved_today ;;
      description: "True if Ticket is solved at that point in Time."
    }

    dimension: has_been_transferred_from_another_group {
      type: yesno
      hidden: yes
      sql: ${TABLE}.has_been_transferred_from_another_group ;;
      description: "True if Ticket has been transferred from another group since the day before"
    }

    dimension: has_been_transferred_from_another_group_category {
      type: yesno
      hidden: yes
      sql: ${TABLE}.has_been_transferred_from_another_group_category ;;
      description: "True if Ticket has been transferred from another group category since the day before."
    }

    dimension: is_transferred_to_another_group_tomorrow {
      type: yesno
      hidden: yes
      sql: ${TABLE}.has_been_transferred_from_another_group_category ;;
      description: "True if Ticket is transferring from this group to another tomorrow"
    }

    dimension: is_transferred_to_another_group_category_tomorrow {
      type: yesno
      hidden: yes
      sql: ${TABLE}.is_transferred_to_another_group_category_tomorrow ;;
      description: "True if Ticket is transferring from this group category to another tomorrow"
    }

    dimension: escalations_to_zd {
      type: number
      hidden: yes
      sql: ${TABLE}.escalations_to_zd ;;
      description: "Number of escalations made to other Zendesk tickets on this day"
    }

    dimension: escalations_to_jira {
      type: number
      hidden: yes
      sql: ${TABLE}.escalations_to_jira ;;
      description: "Number of escalations made to Jira on this day"
    }

    dimension: incorrect_escalations_to_zd {
      type: number
      hidden: yes
      sql: ${TABLE}.incorrect_escalations_to_zd ;;
      description: "Number of incorrect escalations made to other Zendesk tickets on this day"
    }

    dimension: incorrect_escalations_to_jira {
      type: number
      hidden: yes
      sql: ${TABLE}.incorrect_escalations_to_jira ;;
      description: "Number of incorrect escalations made to Jira on this day"
    }


#}
  }
