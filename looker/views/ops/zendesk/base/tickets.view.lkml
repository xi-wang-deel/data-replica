include: "tickets.view.lkml"

view: tickets{
  sql_table_name:
    -- if dev -- dev_analytics.zendesk.zendesk_support_deel__tickets
    -- if prod -- analytics.zendesk.zendesk_support_deel__tickets
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets base table;;

#}

##################
#---DIMENSIONS---#
##################

#{

    dimension: id {
      primary_key: yes
      hidden: yes
      type: number
      sql: ${TABLE}.ticket_id ;;
      link: {
        label: "Zendesk Ticket Lookup"
        url: "/dashboards/zendesk::ticket_lookup?Ticket={{ value }}"
        icon_url: "http://www.looker.com/favicon.ico"
      }
      description: "Primary Key Ticket identifier used by Zendesk"
    }

    dimension: id_direct_link {
      hidden: yes
      type: number
      sql: ${id} ;;
      html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
      description: "Hyperlink to view ticket in Zendesk"
    }

    dimension: assignee_id {
      hidden: yes
      type: number
      sql: ${TABLE}.assignee_id ;;
      description: "The agent currently assigned to the ticket"
    }

    dimension: brand_id {
      group_label: "Brand"
      hidden: yes
      type: number
      sql: ${TABLE}.brand_id ;;
      description: "Enterprise only. The ID of the brand a ticket is associated with"
    }

    dimension: ticket_linked_organization_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.ticket_linked_organization_id ;;
      description: "Organization ID tag inserted in ticket"
    }

    dimension: external_id {
      hidden: yes
      type: string
      sql: ${TABLE}.external_id ;;
      description: "An ID you can use to link Zendesk Support tickets to local records"
    }

    dimension: forum_topic_id {
      hidden: yes
      type: number
      sql: ${TABLE}.forum_topic_id ;;
      description: "The topic a ticket originated from, if any"
    }

    dimension: group_id {
      hidden: yes
      type: number
      sql: ${TABLE}.group_id ;;
      description: "The group a ticket is assigned to"
    }


    dimension: allow_channelback {
      hidden: yes
      type: yesno
      sql: ${TABLE}.is_allow_channelback ;;
      description: "Is false if channelback is disabled, true otherwise. Only applicable for channels framework ticket"
    }

    dimension_group: created {
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        minute30,
        date,
        week,
        week_of_year,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month,
        month_name
      ]
      sql: ${TABLE}.created_at ;;
      description: "This dimension represents the timestamp when an issue was created. It provides information about the exact date and time an issue was initially reported or registered within the system. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue creation over different time intervals and identifying any patterns or trends in issue creation over time."
    }

    dimension: hofy_product_area {
      label: "Hofy Product Area"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.hofy_product_area ;;
      description: "Hofy Groups use this field to identify the ticket Root Cause, similar to 'Root Cause - Support field' used accross L1/L2 tickets."
    }

    dimension: custom_root_cause_support {
      label: "Root Cause - Support"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.custom_root_cause_support ;;
      description: "L1 Support assignes a root cause to identify and address the underlying issues related to the ticket"
    }


    dimension: ticket_absorbed_by{
      label: " Ticket Absorbed by"
      group_label: "Absorption"
      type: string
      sql: ${TABLE}.ticket_absorbed_by;;
      description: "Indicates what Level absorbed aka resolved the ticket. Applies if ticket is 'inbound',RC is not 'other__random/spam__random/spam' & doesnt have any of these tags 'alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed'
      Business Owner: Hamdy Mohamed."
    }

  dimension: absorbed_by_level {
    label: " Absorbed by level"
    group_label: "Absorption V2"
    type: string
    sql: ${TABLE}.absorbed_by_level ;;
    description: "For tickets that start in L1 support, this is the level that absorbs the enquiry. For escalated cases this is either L2, L3 or Scale. For non-escalated cases, it is L1."
  }

    dimension: absorbed_by_group {
      label: " Absorbed by group"
      group_label: "Absorption V2"
      type: string
      sql: ${TABLE}.absorbed_by_group ;;
      description: "For tickets that start in L1 support, this is the group that absorbs the enquiry. For escalated cases this is either often an L2 or L3 group. For non-escalated cases, it is a L1"
    }

    dimension: core_ops_program {
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.core_ops_program ;;
      description: "Core Ops Program linked to the ticket Root Cause"
    }

    dimension: timezone {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.timezone ;;
      description: "Core Ops Program linked to the ticket Root Cause"
    }

    dimension: ticket_escalated_from {
      group_label: "Escalated From"
      type: string
      sql: ${TABLE}.escalated_from_ticket_id ;;
      html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
      link: {
        label: "Zendesk Ticket"
        url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
        icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
      }
      description: "Indicates the Ticket ID for the original escalated ticket"
    }

    dimension: ticket_escalated_from_priority {
      group_label: "Escalated From"
      type: string
      sql: ${TABLE}.ticket_escalated_from_priority ;;
      description: "Indicates the Priority for the original escalated ticket"
    }

    dimension_group: ticket_escalated_from_created {
      group_label: "Escalated From"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        minute30,
        date,
        week,
        week_of_year,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month,
        month_name
      ]
      sql: ${TABLE}.ticket_escalated_from_created_at ;;
      description: "Indicates the creation timestamp for the original escalated ticket"
    }

    dimension: ex_escalated_ticket {
      group_label: "Escalated Ticket"
      type: string
      sql: ${TABLE}.ex_escalated_ticket_id ;;
      description: "Indicates the Ticket ID for the HRX escalation"
    }

    dimension: fin_crime_escalated_ticket {
      group_label: "Escalated Ticket"
      type: string
      sql: ${TABLE}.fin_crime_escalated_ticket_id ;;
      description: "Indicates the Ticket ID for the Fincrime escalation"
    }

    dimension: payroll_escalated_ticket {
      group_label: "Escalated Ticket"
      type: string
      sql: ${TABLE}.payroll_escalated_ticket_id ;;
      description: "Indicates the Ticket ID for the Payroll escalation"
    }

    dimension: legal_escalated_ticket {
      group_label: "Escalated Ticket"
      type: string
      sql: ${TABLE}.legal_escalated_ticket_id ;;
      description: "Indicates the Ticket ID for the Legal escalation"
    }

    dimension: mobility_escalated_ticket {
      group_label: "Escalated Ticket"
      type: string
      sql: ${TABLE}.mobility_escalated_ticket_id ;;
      description: "Indicates the Ticket ID for the Mobility escalation"
    }

    dimension: global_payroll_escalated_ticket {
      group_label: "Escalated Ticket"
      type: string
      sql: ${TABLE}.global_payroll_escalated_ticket_id ;;
      description: "Indicates the Ticket ID for the GP escalation"
    }

    dimension: deel_ai_conversation_id {
      label: "Deel AI Conversation ID"
      group_label: "IDs"
      type: string
      sql: ${TABLE}.deel_ai_conversation_id ;;
      html: <a href="https://wiki.deel.network/a/ai-conversations" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16>{{ value }}</a> ;;
      description: "This field represents the unique identifier (ID) linking to the associated conversation in Deel AI for Zendesk tickets. It is used to track and reference specific conversations that have been taken place within the support process, ensuring that any related AI-driven interactions are correctly linked to the corresponding support ticket in Zendesk."
    }

    dimension: zowie_conversation_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}.zowie_conversation_id ;;
      html: <a href="https://deel.app.getzowie.com/e/9c2088c76c8e493781e99d1081755870/inbox/all/conversations/{{ value }}" target="_blank"><img src="https://www.svgrepo.com/show/361202/hubot.svg" height=16 width=16> {{ value }}</a> ;;
      description: "This field represents the unique identifier (ID) linking to the associated conversation in Zowie provider for Zendesk tickets. It is used to track and reference specific conversations that have been taken place within the support process, ensuring that any related Zowie interactions are correctly linked to the corresponding support ticket in Zendesk."
    }

    dimension: escalated_side_ticket_id {
      group_label: "Escalated Side Ticket"
      type: string
      sql: ${TABLE}.escalated_side_ticket_id ;;
      html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
      link: {
        label: "Zendesk Ticket"
        url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
        icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
      }
      description: "Indicates the Ticket ID for the side ticket escalation"
    }

    dimension: escalated_side_ticket_status {
      group_label: "Escalated Side Ticket"
      type: string
      sql: ${TABLE}.escalated_side_ticket_status ;;
      description: "Indicates the status for the side ticket escalation"
    }

    dimension: escalated_side_ticket_priority {
      group_label: "Escalated Side Ticket"
      type: string
      sql: ${TABLE}.escalated_side_ticket_priority ;;
      description: "Indicates the piority for the side ticket escalation"
    }

    dimension: escalated_ticket_assignee {
      group_label: "Escalated Side Ticket"
      type: string
      sql: ${TABLE}.escalated_ticket_assignee ;;
      description: "Indicates the assignee for the side ticket escalation"
    }


### this dimension is to know the group the escalated ticket was assigned to and calculate measures
    # dimension: escalated_ticket_handoffed_to {
    #   group_label: "Escalated Side Ticket"
    #   type: string
    #   sql: ${TABLE}.escalated_ticket_handoffed_to ;;
    #   description: "Indicates the destination for the ticket escalation"
    # }

    dimension_group: escalated_at {
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.max_escalated_at ;;
      description: "Indicates the escalation timestamp for the ticket escalated"
    }


    dimension: is_jira_escalated {
      label: "Is JIRA Escalated?"
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.jira_escalated_at is not null ;;
      description: "Is true if a ticket has been escalated to JIRA in ZD. Ticket has any of these tags: 'jira_escalated', 'jira_update', 'jira_assignee_updated', 'jira_created', 'jira_solved', 'jira_in_progress'"
    }

    dimension: is_variance_used {
      label: "Is Tagged variance_used"
      type: yesno
      group_label: "G2N Variance"
      sql: ${TABLE}.is_variance_used ;;
      description: "True if variance_used tag has been added to the ticket"
    }

    dimension: is_variance_reason_unclear {
      label: "Is Tagged variance_reason_unclear"
      type: yesno
      group_label: "G2N Variance"
      sql: ${TABLE}.is_variance_reason_unclear ;;
      description: "True if variance_reason_unclear tag has been added to the ticket"
    }

    dimension: g2n_was_the_variance_report_used {
      label: "Was the Variance Report Used?"
      type: yesno
      group_label: "G2N Variance"
      sql: ${TABLE}.g2n_was_the_variance_report_used;;
      description: "This field captures whether the variance report was utilized in handling the Zendesk support ticket. It is derived from the `custom_was_the_variance_report_used_` column, excluding null values."
    }

    dimension: g2n_why_do_we_still_need_to_escalate {
      label: "Why do we still need to Escalate?"
      type: string
      group_label: "G2N Variance"
      sql: ${TABLE}.g2n_why_do_we_still_need_to_escalate ;;
      description: "This field describes reasons for escalation, reflecting additional needs for escalation in handling Zendesk support tickets. Based on the `custom_why_do_we_still_need_to_escalate_` column, excluding null values."
    }

    dimension: g2n_what_was_the_reason_provided {
      label: "What was the Reason Provided?"
      type: string
      group_label: "G2N Variance"
      sql: ${TABLE}.g2n_what_was_the_reason_provided ;;
      description: "This field indicates reasons given for the support action taken on the ticket, based on the `custom_what_was_the_reason_provided_` field, excluding null values."
    }

    dimension: g2n_have_you_been_overpaid_or_underpaid {
      label: "Have you been Over or Underpaid?"
      type: string
      group_label: "G2N Variance"
      sql: ${TABLE}.g2n_have_you_been_overpaid_or_underpaid ;;
      description: "This field captures information on overpayment or underpayment issues reported, based on the `CUSTOM_HAVE_YOU_BEEN_OVERPAID_OR_UNDERPAID_` column, excluding null values."
    }

    dimension: is_escalated_to_jira_eng_l3 {
      label: "Is JIRA Escalated to Eng (L3)?"
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_escalated_to_jira_eng_l3;;
      description: "Is true if a ticket has been escalated to JIRA in ZD and the JIRA issue type is (ENG - Escalations or Payments Operations - Escalations). Ticket has any of these tags: 'jira_escalated', 'jira_update', 'jira_assignee_updated', 'jira_created', 'jira_solved', 'jira_in_progress'"
    }


    dimension: is_submitted_during_employee_onboarding {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.is_submitted_during_employee_onboarding ;;
      description: "Ticket was created between starting employee onboarding and last update of onboarding or onbording completion."
    }

    dimension_group: jira_escalated_at {
      label: "JIRA Escalated At"
      group_label: "Escalations"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.jira_escalated_at ;;
      description: "Timestamp for the Jira escalation - Has inserted any of these tags:'jira_escalated', 'jira_update', 'jira_assignee_updated', 'jira_created', 'jira_solved', 'jira_in_progress'"
    }

    dimension: jira_escalated_team_owner {
      label: "JIRA Escalated Team Owner"
      group_label: "Escalations"
      type: string
      sql: ${TABLE}.jira_escalated_team_owner ;;
      description: "Team Owner for the Jira escalation"
    }

    ######## Spam filters ########

    dimension: is_spam_root_cause {
      label: "Is Spam Root Cause?"
      type: yesno
      group_label: "Spam Flags"
      sql: ${TABLE}.is_spam_root_cause ;;
      description: "Boolean to indicate if the root cause on the ticket is considered spam"
    }

    dimension: was_closed_in_under_1_sec {
      label: "Was Closed in Under 1 Second?"
      type: yesno
      group_label: "Spam Flags"
      sql: ${TABLE}.was_closed_in_under_1_sec ;;
      description: "True if the time between ticket created and ticket first closed is less than 1 second"
    }

    dimension: exclude_from_analytics {
      label: "Exclude from Analytics?"
      type: yesno
      group_label: "Spam Flags"
      sql: ${TABLE}.exclude_from_analytics ;;
      description: "True if the ticket either has a spam root cause or was closed in less than 1 second"
    }


    ######## ESCALATIONS ########

    dimension: escalation_decline_reason {
      label: "Escalation Decline Reason"
      type: string
      group_label: "[NEW] Escalations to this ticket"
      sql: ${TABLE}.escalation_decline_reason ;;
      description: "Reason why the escalation to this ticket was declined (only filled for escalated tickets)"
    }

    dimension: direct_escalations {
      group_item_label: "Direct Escalations"
      group_label: "[NEW] Escalations from this ticket"
      type: number
      sql: ${TABLE}.direct_escalations ;;
      description: "Number of escalations made directly from this ticket; including Zendesk and Jira"
    }

    dimension: direct_jira_escalations {
      group_item_label: "Direct Jira Escalations"
      group_label: "[NEW] Escalations from this ticket"
      type: number
      sql: ${TABLE}.direct_jira_escalations ;;
      description: "Number of Jira escalations made directly from this ticket"
    }

    dimension: direct_zd_escalations {
      group_item_label: "Direct Zendesk Escalations"
      group_label: "[NEW] Escalations from this ticket"
      type: number
      sql: ${TABLE}.direct_zd_escalations ;;
      description: "Number of Zendesk escalations made directly from this ticket"
    }

    dimension: direct_deescalations {
      group_item_label: "Direct Deescalations"
      group_label: "[NEW] Deescalations from this ticket"
      type: number
      sql: ${TABLE}.direct_deescalations ;;
      description: "Number of deescalations made directly from this ticket"
    }

    dimension: is_incorrectly_escalated_ticket {
      group_item_label: "Is Incorrectly Escalated?"
      group_label: "[NEW] Escalations to this ticket"
      type: yesno
      sql: ${TABLE}.is_incorrectly_escalated_ticket ;;
      description: "True if this ticket was incorrectly escalated"
    }

    dimension: escalated_to_group_list {
      group_item_label: "Escalated to Group List"
      group_label: "[NEW] Escalations from this ticket"
      type: string
      sql: ${TABLE}.escalated_to_group_list ;;
      description: "List of distinct groups that this ticket is escalated to. If there was a deescalation, this could be an L1 group."
    }

    dimension: last_escalated_to_group {
      group_item_label: "Escalated to Group"
      group_label: "[NEW] Escalations from this ticket"
      type: string
      sql: ${TABLE}.last_escalated_to_group ;;
      description: "The group that this ticket was most recently escalated to. If there was a deescalation, this could be an L1 group"
    }

    dimension: last_escalated_to_level {
      group_item_label: "Escalated to Level"
      group_label: "[NEW] Escalations from this ticket"
      type: string
      sql: ${TABLE}.last_escalated_to_level ;;
      description: "The level that this ticket was most recently escalated to. If there was a deescalation, this could be L1"
    }

    dimension: escalated_from_group {
      group_item_label: "Escalated from Group"
      group_label: "[NEW] Escalations to this ticket"
      type: string
      sql: ${TABLE}.escalated_from_group ;;
      description: "The group that this ticket was escalated from."
    }

    dimension: escalated_from_level {
      group_item_label: "Escalated from Level"
      group_label: "[NEW] Escalations to this ticket"
      type: string
      sql: ${TABLE}.escalated_from_level ;;
      description: "The level that this ticket was escalated from"
    }

    dimension: is_this_an_escalated_ticket_from_l1 {
      group_item_label: "Escalated from L1?"
      group_label: "[NEW] Escalations to this ticket"
      type: yesno
      sql: ${TABLE}.is_this_an_escalated_ticket_from_l1 ;;
      description: "Boolean to indicate if the ticket where this was escalated from was L1."
    }

    dimension: is_this_an_escalated_ticket {
      group_item_label: "Is an Escalated Ticket?"
      group_label: "[NEW] Escalations to this ticket"
      type: yesno
      sql: ${TABLE}.is_this_an_escalated_ticket ;;
      description: "Boolean to indicate if the ticket where this was escalated from was L1."
    }

    dimension: incorrect_escalations_from_this_ticket {
      group_item_label: "Incorrect Escalations"
      group_label: "[NEW] Escalations from this ticket"
      type: number
      sql: ${TABLE}.incorrect_escalations_from_this_ticket ;;
      description: "Number of incorrect escalations from this ticket"
    }

    dimension: incorrect_zd_escalations_from_this_ticket {
      group_item_label: "Incorrect Zendesk Escalations"
      group_label: "[NEW] Escalations from this ticket"
      type: number
      sql: ${TABLE}.incorrect_zd_escalations_from_this_ticket ;;
      description: "Number of incorrect Zendesk escalations from this ticket"
    }

    dimension: incorrect_jira_escalations_from_this_ticket {
      group_item_label: "Incorrect Jira Escalations"
      group_label: "[NEW] Escalations from this ticket"
      type: number
      sql: ${TABLE}.incorrect_jira_escalations_from_this_ticket ;;
      description: "Number of incorrect Jira escalations from this ticket"
    }

    dimension: is_l1_customer_support_ticket {
      group_item_label: "Is L1 Support Ticket?"
      group_label: "» Tickets"
      type: yesno
      sql: ${TABLE}.is_l1_customer_support_ticket ;;
      description: "Boolean to indicate if this ticket is considered a customer support ticket.
      It takes into account several filters;
      tagged 'support_ticket',
      does not have a spam root cause,
      the requester is not within Customer Support in Deel,
      is not auto closed
      is not 'Support Internal requests'"
    }


    ######## SLAs - WAS BREACHED flags ########

    dimension: was_resolution_time_sla_breached {
      group_item_label: "Was TRT SLA Breached?"
      group_label: "SLAs - TRT"
      type: yesno
      sql: ${TABLE}.was_resolution_time_sla_breached ;;
      description: "Is true if resolution time was breached at least once."
    }

    dimension: was_requester_wait_time_sla_breached {
      group_label: "SLAs - TPT (excluding pending and solved)"
      group_item_label: "Was TPT SLA Breached?"
      type: yesno
      sql: ${TABLE}.was_requester_wait_time_sla_breached ;;
      description: "Is true if requester wait time was breached at least once."
    }

    dimension: was_periodic_update_time_sla_breached {
      group_label: "SLAs - Periodic Update"
      type: yesno
      sql: ${TABLE}.was_periodic_update_time_sla_breached ;;
      description: "Is true if periodic update time SLA was breached at least once."
    }

    dimension: was_first_reply_time_sla_breached {
      group_label: "SLAs - FRT"
      type: yesno
      sql: ${TABLE}.was_first_reply_time_sla_breached ;;
      description: "Is true if First Reply Time was breached at least once."
    }

    dimension: was_next_reply_time_sla_breached {
      group_label: "SLAs - NRT"
      group_item_label: "Was NRT SLA Breached?"
      type: yesno
      sql: ${TABLE}.was_next_reply_time_sla_breached ;;
      description: "Is true if Next Reply Time was breached at least once."
    }

    dimension: was_agent_work_time_sla_breached {
      group_label: "SLAs - Actionable Time (Open/New)"
      group_item_label: "Was NRT SLA Breached?"
      type: yesno
      sql: ${TABLE}.was_agent_work_time_sla_breached ;;
      description: "Is true if Next Reply Time was breached at least once."
    }

    ######## SLAs - is currently breached flags ########

    dimension: is_resolution_time_last_breach_still_unfulfilled {
      group_item_label: "Is Still Breached?"
      group_label: "SLAs - TRT"
      type: yesno
      sql: ${TABLE}.is_resolution_time_last_breach_still_unfulfilled ;;
      description: "Is true if Resolution Time last breach is still active."
    }

    dimension: is_requester_wait_time_last_breach_still_unfulfilled {
      group_label: "SLAs - TPT (excluding pending and solved)"
      group_item_label: "Is Still Breached?"
      type: yesno
      sql: ${TABLE}.is_requester_wait_time_last_breach_still_unfulfilled ;;
      description: "Is true if Requester Wait Time last breach is still active."
    }

    dimension: is_first_reply_time_last_breach_still_unfulfilled {
      group_label: "SLAs - FRT"
      group_item_label: "Is Still Breached?"
      type: yesno
      sql: ${TABLE}.is_first_reply_time_last_breach_still_unfulfilled ;;
      description: "Is true if First Reply Time SLA last breach is still active."
    }

    dimension: is_next_reply_time_last_breach_still_unfulfilled {
      group_item_label: "Is Last Breach Still Unfulfilled?"
      group_label: "SLAs - NRT"
      type: yesno
      sql: ${TABLE}.is_next_reply_time_last_breach_still_unfulfilled ;;
      description: "Is true if Next Reply Time last breach is still active."
    }

    dimension: is_periodic_update_time_last_breach_still_unfulfilled {
      group_label: "SLAs - Periodic Update"
      group_item_label: "Is Last Breach Still Unfulfilled?"
      type: yesno
      sql: ${TABLE}.is_periodic_update_time_last_breach_still_unfulfilled ;;
      description: "Is true if Periodic Update Time last breach is still active."
    }

    dimension: is_agent_work_time_last_breach_still_unfulfilled {
      group_label: "SLAs - Actionable Time (Open/New)"
      group_item_label: "Is Still Breached?"
      type: yesno
      sql: ${TABLE}.is_agent_work_time_last_breach_still_unfulfilled ;;
      description: "Is true if Agent Work Time last breach is still active."
    }

    ######## SLAs - Instances ########

    dimension: next_reply_time_sla_instances {
      group_item_label: "SLA Instances"
      group_label: "SLAs - NRT"
      type: number
      sql: ${TABLE}.next_reply_time_sla_instances ;;
      description: "Number of times the Next Reply Time was applied to the ticket."
    }

    dimension: periodic_update_time_sla_instances {
      group_label: "SLAs - Periodic Update"
      group_item_label: "SLA Instances"
      type: number
      sql: ${TABLE}.periodic_update_time_sla_instances ;;
      description: "Number of times the Periodic Update time SLA was applied."
    }

    ## fields below are hidden as there should only be one instance per ticket
    dimension: requester_wait_time_sla_instances {
      hidden: yes
      label: "TPT SLA Instances"
      group_label: "SLAs - TPT (excluding pending and solved)"
      type: number
      sql: ${TABLE}.requester_wait_time_sla_instances ;;
      description: "Number of times the TPT SLA was applied."
    }

    dimension: first_reply_time_sla_instances {
      hidden: yes
      group_label: "SLAs - FRT"
      type: number
      sql: ${TABLE}.first_reply_time_sla_instances ;;
      description: "Number of times the First Reply Time was applied."
    }

    dimension: agent_work_time_sla_instances {
      group_item_label: "SLA Instances"
      group_label: "SLAs - Actionable Time (Open/New)"
      hidden: yes
      type: number
      sql: ${TABLE}.agent_work_time_sla_instances ;;
      description: "Number of times the Agent Work Time was applied to the ticket."
    }

    dimension: resolution_time_sla_instances {
      group_label: "SLAs - TRT"
      hidden: yes
      type: number
      sql: ${TABLE}.resolution_time_sla_instances ;;
      description: "Number of times the resolution time SLA was applied."
    }

    ######## SLAs - Breaches ########

    dimension: next_reply_time_sla_breaches {
      group_item_label: "SLA Breach Instances"
      group_label: "SLAs - NRT"
      type: number
      sql: ${TABLE}.next_reply_time_sla_breaches ;;
      description: "Number of times the Next Reply Time was breached."
    }

    dimension: periodic_update_time_sla_breaches {
      group_item_label: "SLA Breach Instances"
      group_label: "SLAs - Periodic Update"
      type: number
      sql: ${TABLE}.periodic_update_time_sla_breaches ;;
      description: "Number of times the Periodic Update Time was breached on the ticket."
    }

    ## fields below are hidden as there should only be one breach per ticket
    dimension: first_reply_time_sla_breaches {
      hidden: yes
      group_label: "SLAs - FRT"
      type: number
      sql: ${TABLE}.first_reply_time_sla_breaches ;;
      description: "Number of times the First Reply Time was breached."
    }

    dimension: resolution_time_sla_breaches {
      hidden: yes
      group_label: "SLAs - TRT"
      type: number
      sql: ${TABLE}.resolution_time_sla_breaches ;;
      description: "Number of times the Resolution Time was breached."
    }

    dimension: requester_wait_time_sla_breaches {
      hidden: yes
      group_label: "SLAs - TPT (excluding pending and solved)"
      type: number
      sql: ${TABLE}.requester_wait_time_sla_breaches ;;
      description: "Number of times the Requester Wait Time was breached."
    }

    dimension: agent_work_time_sla_breaches {
      hidden: yes
      group_label: "SLAs - Actionable Time (Open/New)"
      type: number
      sql: ${TABLE}.agent_work_time_sla_breaches ;;
      description: "Number of times the Agent Work Time was breached."
    }

    ######## SLAs - Timers ########

    dimension: requester_wait_time_business_seconds {
      group_label: "SLAs - TPT (excluding pending and solved)"
      group_item_label: "Business Minutes"
      type: number
      sql: ${TABLE}.requester_wait_time_business_seconds ;;
      description: "Total time spent working on a ticket, excluding weekends. Time from ticket created until finally solved. Excluding time spent in solved and pending. If ticket is not in solved/closed then this is null."
    }

    dimension: requester_wait_time_calendar_seconds {
      group_label: "SLAs - TPT (excluding pending and solved)"
      group_item_label: "Calendar Minutes"
      type: number
      sql: ${TABLE}.requester_wait_time_calendar_seconds ;;
      description: "Total time spent working on a ticket. Time from ticket created until finally solved. Excluding time spent in solved and pending. If ticket is not in solved/closed then this is null."
    }

    dimension: agent_work_time_business_seconds {
      group_label: "SLAs - Actionable Time (Open/New)"
      group_item_label: "Business Minutes"
      type: number
      sql: ${TABLE}.agent_work_time_business_seconds ;;
      description: "Total time spent working on a ticket, excluding weekends. Time from ticket created until finally solved. Excluding time spent in solved, hold and pending. If ticket is not in solved/closed then this is null."
    }

    dimension: agent_work_time_calendar_seconds {
      group_label: "SLAs - Actionable Time (Open/New)"
      group_item_label: "Calendar Minutes"
      type: number
      sql: ${TABLE}.agent_work_time_calendar_seconds ;;
      description: "Total time spent working on a ticket. Time from ticket created until finally solved. Excluding time spent in solved, hold and pending. If ticket is not in solved/closed then this is null."
    }

    dimension: avg_periodic_update_time_business_seconds {
      group_label: "SLAs - Periodic Update"
      group_item_label: "Avg Business Minutes per Ticket"
      type: number
      sql: ${TABLE}.avg_periodic_update_time_business_seconds ;;
      description: "Average Minutes spent in SLA Response, excluding weekends."
    }

    dimension: avg_periodic_update_time_calendar_seconds {
      group_label: "SLAs - Periodic Update"
      group_item_label: "Avg Calendar Minutes per Ticket"
      type: number
      sql: ${TABLE}.avg_periodic_update_time_calendar_seconds ;;
      description: "Average Minutes spent in SLA Response."
    }

    dimension: resolution_time_business_seconds {
      group_item_label: "Business Minutes"
      group_label: "SLAs - TRT"
      type: number
      sql: ${TABLE}.resolution_time_business_seconds ;;
      description: "Total time to solve a ticket, excluding weekends. Time from ticket created until the last time it was moved to solved. Excluding time spend in solved ticket status. If ticket is not in solved/closed then this is null."
    }

    dimension: resolution_time_calendar_seconds {
      group_item_label: "Calendar Minutes"
      group_label: "SLAs - TRT"
      type: number
      sql: ${TABLE}.resolution_time_calendar_seconds ;;
      description: "Total time to solve a ticket. Time from ticket created until the last time it was moved to solved. Excluding time spend in solved ticket status. If ticket is not in solved/closed then this is null."
    }

    dimension: first_reply_time_business_seconds {
      group_label: "SLAs - FRT"
      group_item_label: "Business Minutes"
      type: number
      sql: ${TABLE}.first_reply_time_business_seconds ;;
      description: "In general, this is the time from ticket creation to first public comment from an agent excluding weekends."
    }

    dimension: first_reply_time_calendar_seconds {
      group_label: "SLAs - FRT"
      group_item_label: "Calendar Minutes"
      type: number
      sql: ${TABLE}.first_reply_time_calendar_seconds ;;
      description: "In general, this is the time from ticket creation to first public comment from an agent."
    }

    dimension: avg_next_reply_time_business_seconds {
      group_item_label: "Avg Business Minutes per Ticket"
      label: "Avg NRT Business Minutes per Ticket"
      group_label: "SLAs - NRT"
      type: number
      sql: ${TABLE}.avg_next_reply_time_business_seconds ;;
      description: "Average next reply time across the ticket, excluding weekends. NRT is defined as time between oldest unanswered customer comment and the next public comment from an agent."
    }

    dimension: avg_next_reply_time_calendar_seconds {
      group_item_label: "Avg Calendar Minutes per Ticket"
      label: "Avg NRT Calendar Minutes per Ticket"
      group_label: "SLAs - NRT"
      type: number
      sql: ${TABLE}.avg_next_reply_time_calendar_seconds ;;
      description: "Average next reply time across the ticket, in calendar minutes. NRT is defined as time between oldest unanswered customer comment and the next public comment from an agent."
    }

    dimension: speed_of_answer_business_seconds {
      group_label: "SLAs - Speed of Answer"
      group_item_label: "Business Seconds"
      type: number
      sql: ${TABLE}.speed_of_answer_business_seconds ;;
      description: "Number of seconds from when the ticket is first assigned, to the first public agent comment; excluding weekends"
    }

    dimension: speed_of_answer_calendar_seconds {
      group_label: "SLAs - Speed of Answer"
      group_item_label: "Calendar Seconds"
      type: number
      sql: ${TABLE}.speed_of_answer_calendar_seconds ;;
      description: "Number of seconds from when the ticket is first assigned, to the first public agent comment; including weekends"
    }

    ######## SLAs - Breach Timestamps ########

    dimension_group: resolution_time_breached_at {
      label: "TRT Breached At"
      group_label: "SLAs - TRT"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
      ]
      sql: ${TABLE}.resolution_time_breached_at ;;
      description: "Resolution Time SLA breach Timestamp"
    }

    dimension_group: requester_wait_time_breached_at {
      label: "TPT (excl pending, solved) Breached At"
      group_label: "SLAs - TPT (excluding pending and solved)"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
      ]
      sql: ${TABLE}.requester_wait_time_breached_at ;;
      description: "Requester Wait Time SLA breach Timestamp"
    }

    dimension_group: agent_work_time_breached_at {
      label: "Open/New Time Breached At"
      group_label: "SLAs - Actionable Time (Open/New)"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
      ]
      sql: ${TABLE}.requester_wait_time_breached_at ;;
      description: "Requester Wait Time SLA breach Timestamp"
    }

    dimension_group: periodic_update_time_breached_at {
      label: "Periodic Update Time Breached At"
      group_label: "SLAs - Periodic Update"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
      ]
      sql: ${TABLE}.periodic_update_time_breached_at ;;
      description: "Periodic Wait Time SLA breach Timestamp"
    }

    dimension_group: first_reply_time_breached_at {
      label: "FRT Breached At"
      group_label: "SLAs - FRT"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.first_reply_time_breached_at ;;
      description: "First time that the FRT SLA breached Timestamp"
    }

    dimension_group: next_reply_time_breached_at {
      label: "NRT Breached At"
      group_label: "SLAs - NRT"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
      ]
      sql: ${TABLE}.next_reply_time_breached_at ;;
      description: "First time that the NRT SLA breached Timestamp"
    }

    ######## SLAs - Names ########

    dimension: agent_work_time_sla_name {
      group_item_label: "SLA Name"
      group_label: "SLAs - Actionable Time (Open/New)"
      type: string
      sql: ${TABLE}.agent_work_time_sla_name ;;
      description: "SLA Name assigned to Agent Work Time metric"
    }

    dimension: requester_wait_time_sla_name {
      group_label: "SLAs - TPT (excluding pending and solved)"
      group_item_label: "SLA Name"
      type: string
      sql: ${TABLE}.requester_wait_time_sla_name ;;
      description: "SLA Name assigned to Requester Wait Time metric"
    }

    dimension: first_reply_time_sla_name {
      group_label: "SLAs - FRT"
      group_item_label: "SLA Name"
      type: string
      sql: ${TABLE}.first_reply_time_sla_name ;;
      description: "SLA Name assigned to First Reply Time metric"
    }

    dimension: next_reply_time_sla_name {
      group_label: "SLAs - NRT"
      group_item_label: "SLA Name"
      type: string
      sql: ${TABLE}.next_reply_time_sla_name ;;
      description: "SLA Name assigned to Next Reply Time metric"
    }

    dimension: periodic_update_time_sla_name {
      group_label: "SLAs - Periodic Update"
      group_item_label: "SLA Name"
      type: string
      sql: ${TABLE}.periodic_update_time_sla_name ;;
      description: "SLA Name assigned to Periodic Update Time metric"
    }

    dimension: resolution_time_sla_name {
      group_label: "SLAs - TRT"
      group_item_label: "SLA Name"
      type: string
      sql: ${TABLE}.resolution_time_sla_name ;;
      description: "SLA Name assigned to Resolution Time metric"
    }

    ######## SLAs - Updates after breach ########

    dimension_group: first_status_update_after_breach_at {
      label: "TPT First Status Update after Breach At"
      group_label: "SLAs - Actions after Breach"
      type: time
      timeframes: [
        raw,
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.first_status_update_after_breach_at ;;
      description: "First Status Update Timestamp after Requester Wait Time SLA(TPT) breach took place. Only registered for tickets using Requester Wait Time SLA(TPT)."
    }

    dimension_group: first_comment_after_breach_at {
      label: "TPT First Comment after Breach At"
      group_label: "SLAs - Actions after Breach"
      type: time
      timeframes: [
        raw,
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.first_comment_after_breach_at ;;
      description: "First Comment Timestamp after Requester Wait Time SLA(TPT) breach took place. Only registered for tickets using Requester Wait Time SLA(TPT)."
    }

    dimension_group: first_calcom_booking_started_at {
      group_label: "Calcom Bookings"
      type: time
      timeframes: [
        raw,
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.first_calcom_booking_started_at ;;
      description: "Timestamp of the first calcom booking (not cancelled or rejected) start that is linked to the ticket"
    }

    dimension_group: last_calcom_booking_started_at {
      group_label: "Calcom Bookings"
      type: time
      timeframes: [
        raw,
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.last_calcom_booking_started_at ;;
      description: "Timestamp of the last calcom booking (not cancelled or rejected) start that is linked to the ticket"
    }


    dimension: domain {
      group_label: "Root Cause"
      type: string
      sql: case
            when ${TABLE}.custom_domain = '' then null
            else ${TABLE}.custom_domain
          end;;
      description: "Domain linked to the root cause to identify and address the underlying issues related to the ticket"
    }

    dimension: custom_internal_help_reason {
      group_label: "Internal Help"
      type: string
      sql: ${TABLE}.internal_help_reason ;;
      description: "Reason Agent requests Internal Help from another team member"
    }

    dimension: custom_how_easy_difficult_was_this_to_handle {
      label: "How easy/difficult was this to handle?"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.how_easy_difficult_was_this_to_handle ;;
      description: "Agent defines ticket difficulty"
    }

    dimension: custom_agent_feedback {
      label: "Agent Feedback"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.agent_feedback ;;
      description: "Agents input on an internal process question"
    }

    dimension: custom_is_there_a_relevant_open_deel_article {
      label: "Is there a relevant OpenDeel article?"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.is_there_a_relevant_open_deel_article ;;
      description: "Agent confirms if there is an open deel article related to the ticket issue"
    }

    dimension: custom_is_the_relevant_information_available_in_open_deel {
      label: "Is the relevant information available in OpenDeel?"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.is_the_relevant_information_available_in_open_deel ;;
      description: "Agent confirms if there is an open deel article with relevant information related to the ticket issue"
    }

    dimension: custom_would_you_suggest_adding_it_in_open_deel {
      label: "Would you suggest adding it in OpenDeel?"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.would_you_suggest_adding_it_in_open_deel ;;
      description: "If Agent confirms there is no open deel article with relevant information related to the ticket issue, he can reply yes to this questions & add his feedback"
    }

    dimension: custom_link_to_open_deel_article_used {
      label: "Link to OpenDeel article used"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.link_to_open_deel_article_used ;;
      description: "Agent shares the open deel article related to the ticket issue"
    }

    dimension: custom_was_screen_sharing_used {
      label: "Was screen sharing used?"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.was_screen_sharing_used ;;
      description: "Agent confirms if screensharing function was used with customer"
    }

    dimension: agent_filling_ticket_name {
      label: "DTS Agent"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.agent_filling_ticket_name ;;
      description: "Agent filling in the CX DTS fields in ticket"
    }

    dimension: agent_filling_ticket_team {
      label: "DTS Team"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.agent_filling_ticket_team ;;
      description: "Team of Agents' filling in the CX DTS fields in ticket"
    }

    dimension: agent_filling_ticket_pod {
      label: "DTS POD"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.agent_filling_ticket_pod ;;
      description: "POD of Agents' filling in the CX DTS fields in ticket"
    }

    dimension: agent_assigned_atm_incident_raised {
      label: "Agent Assigned when Incident Raised"
      group_label: "CX Hygiene"
      type: string
      sql: ${TABLE}.agent_assigned_atm_incident_raised ;;
      description: "Indicates Agent assigned the moment the incident was raised"
    }

    dimension: team_assigned_atm_incident_raised {
      label: "Team Assigned when Incident Raised"
      group_label: "CX Hygiene"
      type: string
      sql: ${TABLE}.team_assigned_atm_incident_raised ;;
      description: "Indicates team of Agent assigned the moment the incident was raised"
    }

    dimension: pod_agent_assigned_atm_incident_raised {
      label: "POD Assigned when Incident Raised"
      group_label: "CX Hygiene"
      type: string
      sql: ${TABLE}.pod_agent_assigned_atm_incident_raised ;;
      description: "Indicates POD of Agent assigned the moment the incident was raised"
    }

    dimension: domain_product_team {
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.domain_product_team_mapping ;;
      description: "Product Team linked to the domain & root cause to identify and address the underlying issues related to the ticket"
    }

    dimension: program_mapping {
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.program_mapping ;;
      description: "Program or business area linked to root cause to identify and address the underlying issues related to the ticket"
    }

    dimension: custom_employee_country {
      group_label: "Country"
      type: string
      sql: ${TABLE}.employee_country ;;
      description: "Employee Country* Field & Employee Country(Enterprise)* Field"
    }

    dimension: description {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.description ;;
      description: "The first comment on a ticket"
    }

    dimension_group: due {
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
      sql: ${TABLE}.due_at ;;
      description: "Due Date Timestamp"
    }

    dimension: has_incidents {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.has_incidents ;;
      description: "Is true if a ticket has been marked as a problem, false otherwise"
    }

    dimension_group: last_updated {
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
      sql: ${TABLE}.updated_at ;;
      description: "Timestamp for last status update"
    }

    dimension: organization_id {
      type: number
      hidden: yes
      sql: ${TABLE}.organization_id ;;
      description: "The organization ID of the requester."
    }

    # dimension: priority is exposed in the config file and is formatted; priority_raw used in the priority_rank dimension
    dimension: priority_raw {
      group_label: "Priority"
      type: string
      sql: ${TABLE}.priority ;;
      description: "The urgency with which the ticket should be addressed. Possible values: 'urgent', 'high', 'normal', 'low'"
    }

    dimension: problem_id {
      hidden: yes
      type: number
      sql: ${TABLE}.problem_id ;;
      description: "For tickets of type 'incident', the ID of the problem the incident is linked to"
    }

    dimension: recipient {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.recipient_email ;;
      description: "The original recipient e-mail address of the ticket"
    }

    dimension: requester_id {
      hidden: yes
      type: number
      sql: ${TABLE}.requester_id ;;
      description: "The ID of the user who requested the ticket"
    }

    dimension: status {
      label: "Status Name"
      group_label: "Status"
      type: string
      sql: ${TABLE}.status ;;
      description: "The state of the ticket. Possible values: 'new', 'open', pending, 'hold', 'solved', 'closed'"
    }

    dimension: subject {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.subject ;;
      description: "The value of the subject field for this ticket"
    }

    dimension: submitter_id {
      group_label: "Submitter"
      label: "Submitter ID"
      hidden: yes
      type: number
      sql: ${TABLE}.submitter_id ;;
      description: "The ID of the user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket"
    }

    dimension: submitter_name {
      group_label: "Submitter"
      label: "Submitter Name"
      type: string
      sql: ${TABLE}.submitter_name ;;
      description: "The name of the user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket"
    }

    dimension: is_submitter_agent {
      group_label: "Submitter"
      label: "Is Submitter an Agent?"
      type: yesno
      sql: ${TABLE}.is_submitter_agent ;;
      description: "True if the ticket submitter is also a Deel Agent"
    }

    dimension: submitter_team_lead {
      group_label: "Submitter"
      label: "Submitter TL"
      type: string
      sql: ${TABLE}.submitter_team_lead ;;
      description: "The Team of the user who raised the ticket if applicable"
    }

    dimension: submitter_pod {
      group_label: "Submitter"
      label: "Submitter POD"
      type: string
      sql: ${TABLE}.submitter_pod ;;
      description: "The POD of the internal user who raised the ticket."
    }

    dimension: submitter_category {
      group_label: "Submitter"
      label: "Submitter Category"
      type: string
      sql: ${TABLE}.submitter_category ;;
      description: "Indicates if Submitter is an internal Deel member or a Customer."
    }

    dimension: internal_help_requester_team_lead {
      group_label: "Internal Help"
      type: string
      sql: ${TABLE}.internal_help_requester_team_lead ;;
      description: "The Team of the user who requested help"
    }

    dimension: internal_help_requester_pod {
      group_label: "Internal Help"
      type: string
      sql: ${TABLE}.internal_help_requester_pod ;;
      description: "The POD of the user who requested help."
    }

    dimension_group: internal_help_requester_cohort {
      group_label: "Internal Help"
      type: time
      sql: ${TABLE}.internal_help_requester_cohort ;;
      description: "Cohort for the agent requesting internal help"
    }

    dimension_group: internal_help_requester_cohort_starting_flag {
      group_label: "Internal Help"
      type: time
      sql: ${TABLE}.internal_help_requester_cohort_starting_flag ;;
      description: "Time when agents' cohort training period ends"
    }

    dimension: internal_help_requester_cohort_flag_created {
      group_label: "Internal Help"
      type: yesno
      sql: ${TABLE}.internal_help_requester_cohort_flag ;;
      description: "Custom Filter to capture tickets handled by agent once the cohort training period ends. True if Cohort starting date for the agent requesting internal help is greather than the ticket created date"
    }

    dimension: ticket_form_id {
      hidden: yes
      type: number
      sql: ${TABLE}.ticket_form_id ;;
      description: "Enterprise only. The ID of the ticket form to render for the ticket"
    }

    dimension: ticket_link {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.ticket_id  ;;
      html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
      description: "Hyperlink to Zendesk Ticket UI"
    }

    dimension: type {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.type ;;
      description: "The type of ticket. Possible values: 'problem', 'incident', 'question' or 'task'"
    }

    dimension_group: updated {
      type: time
      timeframes: [
        raw,
        hour_of_day,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.updated_at ;;
      description: "Status Update Timestamp"
    }

    #dimension: url {
    #  type: string
    #  sql: ${TABLE}.url ;;
    #  description: "The API URL of this ticket"
    #}

    dimension: via_channel {
      group_label: "Channel"
      type: string
      sql: ${TABLE}.via_channel ;;
      description: "Channel where the converstation occurred: sunshine_conversations_facebook_messenger, sms, mobile, voice, whatsapp, instagram_dm, native_messaging, side_conversation, system, api, web, email, sunshine_conversations_twitter_dm, sample_ticket"
    }

    dimension: via_channel_category {
      group_label: "Channel"
      type: string
      sql: ${TABLE}.via_channel_category ;;
      description: "Custom Channel Category where the converstation occurred:
      ('native_messaging', 'sunshine_conversations_api', 'chat') => 'native_messaging'
      ('email', 'api', 'web', 'system') => 'email'
      ('instagram_dm', 'sunshine_conversations_facebook_messenger', 'sunshine_conversations_twitter_dm', 'whatsapp') => 'social_media'
      'voice' => 'voice'
      ('sms', 'mobile') => 'mobile'
      ('side_conversation', 'sample_ticket') => 'internal'"
    }

    dimension: via_source_from_id {
      label: "Source Ticket ID"
      group_label: "Source"
      type: number
      sql: ${TABLE}.via_source_from_id ;;
      description: "ID of original source ticket"
    }

    dimension: via_source_from_title {
      label: "Source Ticket Title"
      group_label: "Source"
      type: string
      sql: ${TABLE}.via_source_from_title ;;
      description: "Title of original source ticket"
    }

    dimension: via_source_rel {
      label: "Source Ticket Relationship"
      group_label: "Source"
      type: string
      sql: ${TABLE}.relationship_to_source ;;
      description: "Relationship of original source ticket"
    }

    dimension: created_date_category {
      group_label: "Created Date"
      type: string
      sql: ${TABLE}.created_date_category ;;
      description: "Custom creation category - last 30 days or 30 days+"
    }

    dimension: first_group_ever {
      group_label: "Group History"
      type: string
      sql: ${TABLE}.first_group_ever ;;
      description: "First Group ever assigned to ticket"
    }

    dimension: second_group_ever {
      group_label: "Group History"
      type: string
      sql: ${TABLE}.second_group_ever ;;
      description: "2nd Group ever assigned to ticket"
    }

    dimension: last_group_ever {
      group_label: "Group History"
      type: string
      sql: ${TABLE}.last_group_ever ;;
      description: "Last Group ever assigned to ticket"
    }

    dimension: escalated_ticket_last_group_ever {
      group_label: "Escalated Ticket"
      type: string
      sql: ${TABLE}.escalated_ticket_last_group_ever ;;
      description: "Escalated ticket last Group ever assigned to ticket"
    }

    dimension: last_group_ever_incl_escalated_ticket {
      group_label: "Group History"
      type: string
      sql: ${TABLE}.last_group_ever_incl_escalated_ticket ;;
      description: "Last Group ever assigned to ticket including escalated ticket"
    }

    dimension: form_name {
      group_label: "Form"
      type: string
      sql: ${TABLE}.form_name ;;
      description: "Current Form used in the ticket"
    }

    dimension: first_ever_form_name {
      group_label: "Form"
      type: string
      sql: ${TABLE}.first_ever_form_name ;;
      description: "Form used in the ticket creation"
    }

    dimension: request_type {
      label: "What is your request or inquiry related to?"
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.request_type ;;
      description: "Ticket field indicating what is the request about"
    }

    dimension: inbound_or_outbound {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.inbound_or_outbound;;
      description: "Indicates whether the ticket is inbound or outbound based on the role of the ticket submitter and the recipient email.

      - If the submitter's role is either 'agent' or 'admin', the ticket is considered outbound if the recipient email is not null; otherwise, it is considered inbound.
      - The logic evaluates as follows:
      - `is_submitter_agent`: True if the submitter's role is 'agent'.
      - `is_submitter_admin`: True if the submitter's role is 'admin'.
      - `inbound_or_outbound`: 'outbound' if the submitter is either an agent or admin and the recipient email is not null; otherwise, 'inbound'."
    }

    dimension: support_internal_help_request_type {
      group_label: "Internal Help"
      type: string
      sql: ${TABLE}.support_internal_help_request_type;;
      description: "Internal Help Type Field"
    }

    dimension: was_internal_help_requested_on_this_ticket {
      group_label: "Internal Help"
      type: yesno
      sql: ${TABLE}.was_internal_help_requested_on_this_ticket;;
      description: "Indicates whether internal help was requested on this ticket (ie. this ticket triggered someone to create another ticket using the Support form)"
    }

    dimension: type_of_internal_help_requested_on_this_ticket {
      group_label: "Internal Help"
      type: string
      sql: ${TABLE}.type_of_internal_help_requested_on_this_ticket;;
      description: "The type of internal help that was requested on this ticket (ie. the help that this ticket triggered someone to need)
      One of:
      1. assistance_request
      2. transfer_approval
      3. phone_support
      4. reassignment_request
      5. takeover
      6. escalation
      7. fast_lane"
    }

    dimension: internal_help_transfer_approvals_on_this_ticket {
      group_label: "Internal Help"
      type: number
      sql: ${TABLE}.internal_help_transfer_approvals_on_this_ticket;;
      description: "Number of internal help requests triggered from this ticket of the type 'transfer_approval"
    }

    dimension: internal_help_escalations_on_this_ticket {
      group_label: "Internal Help"
      type: number
      sql: ${TABLE}.internal_help_escalations_on_this_ticket;;
      description: "Number of internal help requests triggered from this ticket of the type 'escalations"
    }

    dimension: internal_help_assistance_requests_on_this_ticket {
      group_label: "Internal Help"
      type: number
      sql: ${TABLE}.internal_help_assistance_requests_on_this_ticket;;

      description: "Number of internal help requests triggered from this ticket of the type 'assistance_request"
    }

#dimension: custom_role {
#  group_label: ""
#  type: string
#  sql: ${TABLE}.user_role_in_admin;;
#  description: "User Custom Role"
#}

    dimension: custom_destination_country {
      group_label: "Country"
      type: string
      sql: ${TABLE}.destination_country;;
      description: "Destination Country* used mainly by mobility team"
    }

    dimension: credit_control_reason {
      group_label: "Credit Control"
      type: string
      sql: ${TABLE}.credit_control_reason;;
      description: "Custom field to identify the reason for credit control"
    }

    dimension: long_process_tracker_status {
      label: "Long Process Workbench Tracker Status"
      group_label: "Long Process"
      type: string
      sql:  ${TABLE}.long_process_tracker_status;;
      description: "Indicates whether the ticket is being tracked in the workbench as part of a long process or explains why is not being tracked:

      | Field Value                           | Description                                                                                     |
      |---------------------------------------|-------------------------------------------------------------------------------------------------|
      | tracker_was_productized_before        | Indicates that the tracker was productized before.                                               |
      | case_too_short/edge_case              | The case is too short or is an edge case, so it's not being tracked in the workbench.            |
      | workbench_tracker_created_and_linked  | The workbench tracker was created and linked to the ticket.                                      |
      | tracker/template_in_progress          | The tracker or template is still in progress.                                                    |
      "
    }

    dimension: long_process_workbench_tracker_value {
      label: "Long Process Workbench Tracker Value"
      group_label: "Long Process"
      type: string
      sql: ${TABLE}.long_process_workbench_tracker_value;;
      description: "Captures the specific value related to tracking long processes in workbench. It serves as a reference for monitoring and managing tickets that require extensive processing."
    }

    dimension: is_long_process_workbench_link_valid {
      label: "Is the Long Process Tracker Link Valid?"
      group_label: "Long Process"
      type: yesno
      sql: ${TABLE}.is_long_process_workbench_link_valid;;
      description: "Indicates if the long process tracker workbench link field contains a valid URL that matches the expected format: 'https://admin.deel.network/ops-workbench/'."
    }

    ########## COMMENTS ##### #####

    dimension: number_of_public_comments {
      group_label: "Comments - Public"
      label: "All UserTypes - # Public Comments"
      type: number
      sql: ${TABLE}.number_of_public_comments;;
      description: "The total number of public comments in the ticket, including those made by agents, requesters, and submitters. This metric accounts for all publicly visible interactions within a ticket."
    }

    dimension: number_of_agent_public_comments {
      group_label: "Comments - Public"
      label: "Agent - # Public Comments"
      type: number
      sql: ${TABLE}.number_of_agent_public_comments;;
      description: "The total number of public comments left on the ticket by an agent. This metric includes only the publicly visible comments made by agents handling the ticket."
    }

    dimension: number_of_requester_public_comments {
      group_label: "Comments - Public"
      label: "Requester - # Public Comments"
      type: number
      sql: ${TABLE}.number_of_requester_public_comments;;
      description: "The total number of public comments left on the ticket by the requester. This metric counts only the publicly visible comments made by the individual who is indicated as requester of the ticket."
    }

    dimension: number_of_internal_comments {
      group_label: "Comments - Internal"
      label: "All UserTypes - # Internal Comments"
      type: number
      sql: ${TABLE}.number_of_public_comments;;
      description: "The total number of internal comments in the ticket, including those made by agents, requesters, and submitters."
    }

    dimension: number_of_agent_internal_comments {
      group_label: "Comments - Internal"
      label: "Agent - # Internal Comments"
      type: number
      sql: ${TABLE}.number_of_agent_public_comments;;
      description: "The total number of internal comments left on the ticket by an agent."
    }

    dimension: number_of_requester_internal_comments {
      group_label: "Comments - Internal"
      label: "Requester - # Internal Comments"
      type: number
      sql: ${TABLE}.number_of_requester_internal_comments;;
      description: "The total number of internal comments left on the ticket by the requester."
    }

    dimension: number_of_hrx_public_comments {
      group_label: "Comments - Public"
      label: "Team - # HRX Public Comments"
      type: number
      sql: ${TABLE}.number_of_hrx_public_comments ;;
      description: "The total number of public comments left on the ticket by the HRX team. This metric counts a comment as an HRX public comment only when the comment body contains specific keywords such as 'employee' or 'experience' and is publicly visible."
    }

    dimension_group: last_agent_public_comment_created_at {
      group_label: "Comments - Public"
      label: "Agent - Last Public Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_agent_public_comment_created_at ;;
      description: "Timestamp for the last public comment made by an agent on the ticket. This metric captures the creation time of the most recent agent comment in the ticket."
    }

    dimension_group: first_agent_public_comment_created_at {
      group_label: "Comments - Public"
      label: "Agent - First Public Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.first_agent_public_comment_created_at ;;
      description: "Timestamp for the first public comment made by an agent on the ticket. This metric captures the creation time of the first agent comment in the ticket."
    }

    dimension_group: last_requester_public_comment_created_at {
      group_label: "Comments - Public"
      label: "Requester - Last Public Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_requester_public_comment_created_at ;;
      description: "Timestamp for the last public comment made by the requester on the ticket. This metric captures the creation time of the most recent comment from the ticket requester."
    }

    dimension_group: last_public_comment_created_at {
      group_label: "Comments - Public"
      label: "All UserTypes - Last Public Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_public_comment_created_at ;;
      description: "Timestamp for the last public comment made by any user type on the ticket. This metric captures the creation time of the most recent public comment from the ticket."
    }

    dimension_group: last_cx_public_comment_created_at {
      group_label: "Comments - Public"
      label: "Team - CX Agent Last Public Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_cx_public_comment_created_at ;;
      description: "Timestamp of the last public comment created by a customer support agent on the ticket. A customer support agent is defined as one belonging to a group mapped under either 'Support L1' or 'Support L2' group categories in Zendesk."
    }

    dimension_group: last_hrx_public_comment_created_at {
      group_label: "Comments - Public"
      label: "Team - HRX Agent Last Public Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_hrx_public_comment_created_at ;;
      description: "Timestamp of the last public comment created by an HRX agent on the ticket. A HRX agent is defined as one belonging to a group mapped under either 'HR Experience' group categories in Zendesk."
    }

    dimension_group: last_payroll_public_comment_created_at {
      group_label: "Comments - Public"
      label: "Team - Payroll Agent Last Public Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_payroll_public_comment_created_at ;;
      description: "Timestamp of the last public comment created by a Payroll agent on the ticket. A Payroll agent is defined as one belonging to a group mapped under either 'Payroll' group categories in Zendesk."
    }

    dimension_group: last_hrx_or_payroll_public_comment_created_at {
      group_label: "Comments - Public"
      label: "Team - HRX or Payroll Agent Last Public Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]

      sql: case
            when greatest(coalesce(${last_hrx_public_comment_created_at_raw}, '1901-01-01'::timestamp_ntz), coalesce(${last_payroll_public_comment_created_at_raw}, '1901-01-01'::timestamp_ntz)) = '1901-01-01'
            then null
            else greatest(coalesce(${last_hrx_public_comment_created_at_raw}, '1901-01-01'::timestamp_ntz), coalesce(${last_payroll_public_comment_created_at_raw}, '1901-01-01'::timestamp_ntz))
        end
            ;;
      description: "The timestamp for the last public comment created by either an HRX team member or a payroll team member on the ticket. An HRX team member is defined as one belonging to a group categorized under 'HR Experience' while a payroll team member is defined as one belonging to a group categorized under 'Payroll' in Zendesk. If neither an HRX nor a payroll comment exists, the result will be null. This field captures the most recent comment from these categories, considering the latest timestamp among them."
    }

    dimension: agent_comments_list {
      group_label: "Comments - All(Public/Internal)"
      label: "Agent - Comments Aggregated "
      type: string
      sql: ${TABLE}.agent_comments_list ;;
      description: "List of all comments (both Internal & Public) left on the ticket by agents. This dimension provides a comprehensive view of agent interactions and should be only used with a 'contains' filter to search for specific comments within the comments list."
    }

    dimension: requester_comments_list {
      group_label: "Comments - All(Public/Internal)"
      label: "Requester - Comments Aggregated"
      type: string
      sql: ${TABLE}.requester_comments_list ;;
      description: "List of all comments (both Internal & Public) left on the ticket by requesters. This dimension provides a comprehensive view of requesters interactions and should be only used with a 'contains' filter to search for specific comments within the comments list."
    }

    dimension: all_comments_list {
      group_label: "Comments - All(Public/Internal)"
      label: "All - Comments Aggregated"
      type: string
      sql: ${TABLE}.all_comments_list ;;
      description: "List of all comments (both Internal & Public) left on the ticket by requesters or agents. This dimension provides a comprehensive view of interactions and should be only used with a 'contains' filter to search for specific comments within the comments list."
    }

    dimension_group: last_agent_comment_created_at {
      group_label: "Comments - All(Public/Internal)"
      label: "Agent - Last Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_agent_comment_created_at ;;
      description: "Timestamp for the last comment made by an agent on the ticket, whether internal or public. This metric captures the creation time of the most recent agent comment  in the ticket."
    }

    dimension_group: last_requester_comment_created_at {
      group_label: "Comments - All(Public/Internal)"
      label: "Requester - Last Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_requester_comment_created_at ;;
      description: "Timestamp for the last comment made by the requester on the ticket, whether internal or public. This metric captures the creation time of the most recent comment from the ticket requester."
    }

    dimension_group: last_comment_created_at {
      group_label: "Comments - All(Public/Internal)"
      label: "All UserTypes - Last Comment At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        date,
        time
      ]
      sql: ${TABLE}.last_comment_created_at ;;
      description: "Timestamp for the last comment made by any User Type (Agent or Requester) on the ticket, whether internal or public. This metric captures the creation time of the most recent comment in the ticket."
    }

    dimension: is_public {
      group_label: "Comments - All(Public/Internal)"
      label: "All UserTypes - Is Any Comment Public?"
      type: yesno
      sql: ${TABLE}.is_public ;;
      description: "Is true if any comments are public, false otherwise"
    }



    #########################

    dimension: times_reopened {
      group_label: "Reopens"
      type: number
      sql: ${TABLE}.times_reopened ;;
      description: "Total number of status reopened in ticket"
    }

    dimension: times_l2_escalated {
      group_label: "Escalations"
      type: number
      sql: ${TABLE}.times_l2_escalated ;;
      description: "Counts how many times a Ticket was escalated to Payroll or HRX."
    }

# dimension: deel_advance_decision {
#   group_label: "BO dimensions"
#   type: string
#   sql: ${TABLE}.deel_advance_decision ;;
#   description: "Deel Advance final decision to grant it or not"
# }

# dimension: poa_decision {
#   group_label: "BO dimensions"
#   type: string
#   sql: ${TABLE}.poa_decision ;;
#   description: "Proof of Address final decision to grant it or not"
# }

# dimension: eor_quote_decision {
#   group_label: "BO dimensions"
#   type: string
#   sql:${TABLE}.eor_quote_decision ;;
#   description: "EOR Quote final decision to grant it or not"
# }

# dimension: is_deel_advance_approved {
#   group_label: "BO dimensions"
#   type: yesno
#   sql: ${TABLE}.is_deel_advance_approved ;;
#   description: "True if Deel Advance was approved"

# }

# dimension: is_poa_approved {
#   group_label: "BO dimensions"
#   type: yesno
#   sql:${TABLE}.is_poa_approved ;;
#   description: "True if POA was approved"
# }

# dimension: is_eor_quote_approved {
#   group_label: "BO dimensions"
#   type: yesno
#   sql: ${TABLE}.is_eor_quote_approved ;;
#   description: "True if EOR Quote was approved"
# }

    dimension: is_isaac {
      group_label: "CX Dimensions"
      label: "Is Payment (Isaac) tickets"
      type: yesno
      sql: ${TABLE}.is_isaac ;;
      description: "Tickets handled by Isaac Team(Payment) in ZD. True if tickets have the following tags: 'assigned_to_isaac'"
    }

    dimension: is_layla {
      group_label: "CX Dimensions"
      label: "Is People (Layla) tickets"
      type: yesno
      sql: ${TABLE}.is_layla = true and ${TABLE}.is_client_pod is null;;
      description: "Tickets handled by Layla Team(People) in ZD. True if tickets have the following tags: 'assigned_to_layla' and do not have 'client_pod_1', 'client_pod_2', 'client_pod_3', 'client_pod_4'"
    }

    dimension: is_client_pod {
      group_label: "CX Dimensions"
      label: "Is Client POD tickets"
      type: yesno
      sql: ${TABLE}.is_client_pod = true   ;;
      description: "Tickets handled by Client POD in ZD. True if tickets have the following tags: 'client_pod_1', 'client_pod_2', 'client_pod_3', 'client_pod_4'or any 'client_phone_support_ticket"
    }

    dimension: is_core_pod {
      group_label: "CX Dimensions"
      label: "Is Core POD tickets"
      type: yesno
      sql: ${TABLE}.is_core_pod = true   ;;
      description: "Tickets handled by Core POD in ZD. True if tickets have the following tags: 'cx_core_team'"
    }

    dimension: is_country_pod {
      group_label: "CX Dimensions"
      label: "Is Country POD tickets"
      type: yesno
      sql: ${TABLE}.is_country_pod = true   ;;
      description: "Tickets handled by Country POD in ZD. True if tickets have the following tags: 'cx_country_team', 'cx_country_team_l2'"
    }

    dimension: is_rewiews_and_complaints_pod {
      group_label: "CX Dimensions"
      label: "Is R&C POD tickets"
      type: yesno
      sql: ${TABLE}.is_reviews_pod = true   ;;
      description: "Tickets handled by Reviews & Complaints POD in ZD. True if tickets have the following tags: 'reviews_ticket'"
    }

    dimension: is_platform {
      group_label: "CX Dimensions"
      label: "Is Platform tickets"
      type: yesno
      sql: ${is_layla} = false and ${is_isaac} = false and ${is_norah} = false and ${is_client_pod} = false and ${is_core_pod} = false and ${is_country_pod} = false and ${is_rewiews_and_complaints_pod} = false;;
      description: "Other Tickets that are neither handled by Norah/Isaac/Layla Teams in ZD. True if tickets don't have the following tags : 'assigned_to_isaac', 'assigned_to_layla', 'norah', 'client_pod_1', 'reviews_ticket'"
    }

    dimension: pod_name {
      label: "Tagged POD"
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.tagged_pod ;;
      description: "POD Classification according to these tags:'norah', 'client_pod_1', 'client_pod_2', 'client_pod_3', 'client_pod_4', 'cx_core_team', 'cx_country_team', 'cx_country_team_l2', 'reviews_ticket' & also considering these 2 tags before January 15th 2024 ('assigned_to_isaac', 'assigned_to_layla',). All untagged tickets are considered as POD Core"
    }

    dimension: is_long_hold_exit {
      group_label: "CX Dimensions"
      label: "Has Long_Hold_ Exit Tag"
      type: yesno
      sql: ${TABLE}.is_long_hold_exit = true ;;
      description: "Tickets that have Long Hold Exit Tag. True if tickets have the following tags: 'long_hold_exit"
    }

    dimension: is_fastlane_approved {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.is_fastlane_approved = true ;;
      description: "Tickets that have Fastlane Approved Tag. True if tickets have the following tags: 'fastlane_approved'"
    }

    dimension: is_fastlane_declined {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.is_fastlane_declined = true ;;
      description: "Tickets that have Fastlane Declined Tag. True if tickets have the following tags: 'fastlane_declined'"
    }

    dimension: is_sent_to_fastlane {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${is_fastlane_approved} = 'Yes' or ${is_fastlane_declined} = 'Yes' ;;
      description: "Tickets that were to Fastlane Slack Channel. True if tickets have the following tags: 'fastlane_approved', 'fastlane_declined'"
    }

    dimension: product_area {
      group_label: "Root Cause"
      type: string
      sql:${TABLE}.product_area;;
      description: "Product Area linked to Ticket Root Cause"
    }

    dimension: seconds_spent_on_last_ticket_update {
      label: "Seconds Actioning Last Update"
      group_item_label: "Seconds - Last Update"
      group_label: "Actioned Time"
      type: number
      sql:${TABLE}.seconds_spent_on_last_ticket_update;;
      description: "Number of seconds spent on the last ticket update"
    }

    dimension: total_seconds_spent_on_ticket {
      label: "Total Seconds Actioning Ticket"
      group_item_label: "Seconds - Total"
      group_label: "Actioned Time"
      type: number
      sql:${TABLE}.total_seconds_spent_on_ticket;;
      description: "Total number of seconds spent on this ticket"
    }

    dimension: has_tag_client_churn_risk {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.has_tag_client_churn_risk = true ;;
      description: "True if tickets has tag client_churn_risk."
    }

    dimension: has_tag_csm_to_call_client_or_request_to_call_client {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.has_tag_csm_to_call_client_or_request_to_call_client = true ;;
      description: "True if tickets has tag csm_to_call_client or request_to_call_client."
    }

    dimension: has_tag_upset_client {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.has_tag_upset_client = true ;;
      description: "True if tickets has tag upset_client."
    }

    dimension: has_tag_reviews_no_response_from_user {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.has_tag_reviews_no_response_from_user = true ;;
      description: "True if tickets has tag reviews_no_response_from_user."
    }

    dimension: has_tag_dsat_no_involvement {
      group_label: "DSAT"
      type: yesno
      sql: ${TABLE}.has_tag_dsat_no_involvement = true ;;
      description: "True if tickets has tag dsat_no_involvement."
    }

    dimension: has_tag_admin_reduced_trust {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.tags_admin_reduced_trust = true ;;
      description: "True if tickets has tag admin_reduced_trust."
    }

    dimension: has_tag_dsat_remediation {
      group_label: "DSAT"
      type: yesno
      sql: ${TABLE}.has_tag_dsat_remediation = true ;;
      description: "True if tickets has tag dsat_remediation."
    }

    dimension: has_tag_country_l2_escalated {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.has_tag_country_l2_escalated = true ;;
      description: "True if tickets has a tag {country}_l2_support. L2 Country POD Tickets get assigned this ticket depending on the Country Origin"
    }

    #dimension: has_tag_l1_escalated_to_l2_support {
    #  label: "Is Escalated to L2 Support?"
    #  group_label: "CX Dimensions"
    #  type: yesno
    #  sql: ${TABLE}.has_tag_l1_escalated_to_l2_support = true ;;
    #  description: "True if any L1 tickets has the l2 Escalation tag (escalated_to_l2_support)."
    #}

# dimension: has_poa_tag {
#   group_label: "BO dimensions"
#   type: yesno
#   sql: ${TABLE}.tag_poa = true ;;
#   description: "True if tickets has tag poa_verification."
# }

# dimension: has_advance_tag {
#   group_label: "BO dimensions"
#   type: yesno
#   sql: ${TABLE}.tag_advance = true ;;
#   description: "True if tickets has tag deel_advance."
# }

# dimension: has_eor_quote_tag {
#   group_label: "BO dimensions"
#   type: yesno
#   sql: ${TABLE}.tag_eor_quote = true ;;
#   description: "True if tickets has tag quote_requested."
# }

# dimension: has_eor_amendment_tag {
#   group_label: "BO dimensions"
#   type: yesno
#   sql: ${TABLE}.tag_eor_amendment = true ;;
#   description: "True if tickets has tag amendment_requested."
# }

# dimension: has_eor_quote_or_amendment_tag {
#   group_label: "BO dimensions"
#   type: yesno
#   sql: ${TABLE}.tag_eor_quote_and_amendment = true ;;
#   description: "True if tickets has tag quote_requested or tag amendment_requested."
# }

    dimension: has_tags_to_exclude_for_cx {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.tags_to_exclude_for_cx = true ;;
      description: "True if tickets has a tag requested to be excluded by CX."
    }

    dimension_group: first_escalated {
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        minute30,
        date,
        week,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month,
        month_name
      ]
      sql: ${TABLE}.first_escalated_at ;;
      description: "Timestamp for First Escalation"
    }

    dimension_group: proactive_call_incident_at {
      group_label: "CX Dimensions"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month
      ]
      sql: ${TABLE}.proactive_call_incident_at ;;
      description: "Timestamp for Proactive call incident tags (call_suggested_7days,call_suggested_ai_sentiment,call_suggested_onboarding,call_suggested_multiple_reopens,call_suggested_multiple_reassignments,call_suggested_callme)"
    }

    dimension_group: tag_dsat_no_involvement_at {
      label: "Tagged DSAT No Involvement At"
      group_label: "DSAT"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        minute30,
        date,
        week,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month,
        month_name
      ]
      sql: ${TABLE}.tag_dsat_no_involvement_at ;;
      description: "Timestamp for Tag dsat_no_involvement"
    }

    dimension_group: tag_dsat_remediation_at {
      label: "Tagged DSAT Remediation At"
      group_label: "DSAT"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        minute30,
        date,
        week,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month,
        month_name
      ]
      sql: ${TABLE}.tag_dsat_remediation_at ;;
      description: "Timestamp for Tag dsat_remediation"
    }

    dimension_group: tag_l1_incorrect_level_raise_at {
      label: "L1 Incorrect Level Raise Tagged At"
      group_label: "Tags"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        minute30,
        date,
        week,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month,
        month_name
      ]
      sql: ${TABLE}.tag_l1_incorrect_level_raise_at ;;
      description: "Timestamp tag for 'deescalate_to_support'or 'l1_incorrect_level_raise' "
    }

    dimension_group: tag_escalated_to_phone_support_at {
      label: "L1 Tagged escalated_to_phone_support At"
      group_label: "Tags"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        minute30,
        date,
        week,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month,
        month_name
      ]
      sql: ${TABLE}.tag_escalated_to_phone_support_at ;;
      description: "Timestamp for tag escalated_to_phone_support "
    }

    dimension_group: tag_l1_incident_at {
      label: "Tagged L1_ZD_Incident at"
      group_label: "CX Hygiene"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year,
      ]
      sql: ${TABLE}.tag_l1_incident_at ;;
      description: "Timestamp for tag l1_zd_incident - Owner: Anamarija Tkalec"
    }

    dimension_group: tag_l1_incident_reviewed_at {
      label: "Tagged L1_ZD_Incident_Reviewed at"
      group_label: "CX Hygiene"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year,
      ]
      sql: ${TABLE}.tag_l1_incident_reviewed_at ;;
      description: "Timestamp for tag l1_zd_incident_reviewed - Owner: Anamarija Tkalec"
    }

    dimension: incident_type {
      group_label: "CX Hygiene"
      type: string
      sql: ${TABLE}.incident_type ;;
      description: "Hygiene Field to monitor incident types - Owner: Anamarija Tkalec"
    }

    dimension: has_hygiene_incident {
      group_label: "CX Hygiene"
      #hidden: yes
      type: yesno
      sql: ${tag_l1_incident_at_raw} is not null ;;
      description: "True if Hygiene Field to monitor incident types is not null - Owner: Anamarija Tkalec"
    }

    dimension: has_manager_reviewed {
      group_label: "CX Hygiene"
      type: yesno
      sql: ${TABLE}.has_manager_reviewed is not null and ${TABLE}.has_manager_reviewed != false ;;
      description: "True if Hygiene Field for manager reviewed is not null - Owner: Anamarija Tkalec"
    }

    dimension: is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment {
      group_label: "Payroll"
      type: yesno
      sql: ${TABLE}.is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment ;;
      description: "True if is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment Field for is Yes - Owner: Payroll Team"
    }

    dimension: can_be_handled_by_the_support_team {
      group_label: "Absorption"
      label: "Can be Handled by Support Team?"
      type: yesno
      sql: ${TABLE}.can_be_handled_by_the_support_team ;;
      description: "True if is_the_employee_client_flagging_a_delay_or_error_on_a_payslip_or_payment Field for is Yes - Owner: Payroll Team"
    }

    dimension: reason_for_incident_and_action {
      group_label: "CX Hygiene"
      type: string
      sql: ${TABLE}.reason_for_incident_and_action ;;
      description: "Field to monitor reason for incident - Owner: Anamarija Tkalec"
    }

    dimension: incident_comment {
      group_label: "CX Hygiene"
      type: string
      sql: ${TABLE}.incident_comment ;;
      description: "Hygiene Field to monitor incident comennts - Owner: Anamarija Tkalec"
    }

    dimension: choose_the_stakeholder {
      group_label: "CX Hygiene"
      type: string
      sql: ${TABLE}.choose_the_stakeholder ;;
      description: "Hygiene Field to monitor stakeholder linked to the incident - Owner: Simone Jiao"
    }

    dimension: reason_for_fast_lane {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.reason_for_fast_lane ;;
      description: "Reason to request Support Fast Lane Help"
    }

    dimension: proactive_call_rejection_reason {
      label: "Proactive Call Rejection Reason"
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.proactive_call_rejection_reason ;;
      description: "Custom Field to explain the reason for rejecting the proactive call"
    }

    dimension: proactive_call_rejection_reason_other {
      label: "Proactive Call Rejection Reason (Other)"
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.proactive_call_rejection_reason_other ;;
      description: "Custom Field to explain the reason for rejecting the proactive call when choosing Other"
    }

    dimension: ai_sentiment {
      group_label: "AI"
      label: "AI Sentiment"
      type: string
      sql: ${TABLE}.ai_sentiment ;;
      description: "AI assigns a sentiment to the customer messages in the conversation"
    }

    dimension: ai_sentiment_reasoning {
      group_label: "AI"
      label: "AI Sentiment Reasoning"
      type: string
      sql: ${TABLE}.ai_sentiment_reasoning ;;
      description: "AI assigns a reason for the sentiment it assigned to the customer messages in the conversation"
    }

    dimension: ai_summary {
      group_label: "AI"
      label: "AI Summary"
      type: string
      sql: ${TABLE}.ai_summary ;;
      description: "AI summary of the ticket."
    }

    dimension: ai_sentiment_comment_count {
      group_label: "AI"
      label: "AI Sentiment Comment Count"
      type: number
      sql: ${TABLE}.ai_sentiment_comment_count ;;
      description: "Number of customer Comments the AI analyzed to assign a Sentiment to the conversation. "
    }

    dimension: vensure_issue_reporter_name_and_department {
      group_label: "Vensure"
      type: string
      sql: ${TABLE}.vensure_issue_reporter_name_and_department ;;
      description: "Vensure Form Customfield to identify Reporter & Department"
    }

    dimension: vensure_escalation_topic {
      group_label: "Vensure"
      type: string
      sql: ${TABLE}.vensure_escalation_topic ;;
      description: "Vensure Form Customfield to identify escalation topic"
    }

    dimension: vensure_issue_urgency {
      group_label: "Vensure"
      type: string
      sql: ${TABLE}.vensure_issue_urgency ;;
      description: "Vensure Form Customfield to identify issue urgency"
    }


    dimension: what_action_is_required_from_payroll {
      label: "What action is required from Payroll?"
      group_label: "Payroll"
      type: string
      sql: ${TABLE}.what_action_is_required_from_payroll ;;
      description: "Field for DragonFly / Payroll project - Owner: Mateus Meneghini"
    }

    dimension: internal_request_original_ticket_id {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.internal_request_original_ticket_id ;;
      description: "ID for original ticket where the agent requested internal help"
    }

    dimension: original_ticket_was_incorrectly_escalated {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.original_ticket_was_incorrectly_escalated ;;
      description: "True if original ticket was marked as incorrectly escalated in escalation ticket"
    }

    dimension: pod_priority_case {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.pod_priority_case ;;
      description: " Custom Priority Case Level logic for the POD assigned: - Owner: Yoav Lev Ran
      when tg.tag_isaac = 1 and tg.tags_client_profiletype = 1 and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
      then 'Payments PC1'
      when tg.tag_layla = 1 and tg.tags_client_profiletype = 1 and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
      then 'People PC1'
      when tg.tag_isaac is null and tg.tag_layla is null and tg.tags_client_profiletype = 1 and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
      then 'Platform PC1'
      when tg.tag_isaac = 1 and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1) and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
      then 'Payments PC2'
      when tg.tag_layla = 1 and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1) and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
      then 'People PC2'
      when tg.tag_isaac is null and tg.tag_layla is null and (tg.tags_employee_profiletype = 1 or tg.tags_contractor_profiletype = 1) and (tg.tags_tier_1 = 1 or tg.tags_tier_2 = 1 or tg.tags_strategic = 1 or tg.tags_admin_vip = 1 or tg.tags_admin_reduced_trust = 1)
      then 'Platform PC2'
      when tg.tag_isaac = 1 and tg.tags_tier_1 is null and tg.tags_tier_2 is null and tg.tags_strategic is null and tg.tags_admin_vip is null and tg.tags_admin_reduced_trust is null
      then 'Payments PC3'
      when tg.tag_layla = 1 and tg.tags_tier_1 is null and tg.tags_tier_2 is null and tg.tags_strategic is null and tg.tags_admin_vip is null and tg.tags_admin_reduced_trust is null
      then 'People PC3'
      when tg.tag_isaac is null and tg.tag_layla is null and tg.tags_tier_1 is null and tg.tags_tier_2 is null and tg.tags_strategic is null and tg.tags_admin_vip is null and tg.tags_admin_reduced_trust is null
      then 'Platform PC3'
      "
    }

    dimension: was_first_assigned_to_platform_and_internally_escalated {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.was_first_assigned_to_platform_and_internally_escalated ;;
      description: "True if ticket was 1st assigned to platform pod (tag 'platform_project') and was internally escalated to L2 (tags: 'assigned_to_isaac', 'assigned_to_layla')"
    }

    dimension: platform_internally_escalated_to {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.platform_internally_escalated_to ;;
      description: "Destination Team where the platform L1 ticket (tag 'platform_project') was internally escalated to (tags: 'assigned_to_isaac', 'assigned_to_layla')"
    }

    dimension: brand_name {
      group_label: "Brand"
      type: string
      sql: ${TABLE}.brand_name ;;
      description: "Brand Name indicated inside the ticket"
    }

    dimension: is_brand_active {
      group_label: "Brand"
      label: "Is Brand Active?"
      type: yesno
      sql: ${TABLE}.brand_is_active ;;
      description: "True if brand is active"
    }

    dimension: is_brand_default {
      group_label: "Brand"
      label: "Is Brand Default?"
      type: yesno
      sql: ${TABLE}.brand_is_default ;;
      description: "True if brand is default"
    }

    dimension: admin_tag {
      group_label: "Admin Tags"
      type: string
      sql: ${TABLE}.admin_tag ;;
      description: "Admin category tag assigned in ticket"
    }
    dimension: is_paygroup_tag_in_admin {
      group_label: "Admin Tags"
      type: yesno
      sql: ${TABLE}.is_paygroup_tag_in_admin ;;
      description:  "Identifies tickets from organizations with paygroup tags in Admin ('paygroup', 'pay group customer')"
    }

    dimension: tags {
      group_label: "Tags"
      type: string
      sql: ${TABLE}.all_tags_aggregated ;;
      description: "All tickets tags aggregated"
    }


    dimension: was_platform_tagged {
      group_label: "Tags"
      label: "Is Platform Tagged?"
      type: yesno
      sql: ${TABLE}.tag_platform_project_at is not null ;;
      description: "True if ticket has platform tag: ''platform_project'"
    }

    ##############################################################
    #          DIMENSIONS FOR CX NORAH      #
    ##############################################################

    dimension: is_escalated_by_cx {
      group_label: "Escalations"
      type: yesno
      sql: ${first_escalated_date} is not null ;;
      description: "Tickets Escalated by CX to any L2 team. These tags are considered as a CX escalation: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'jira_update', 'jira_assignee_updated', 'jira_created', 'jira_solved', 'jira_in_progress', 'pop_request_dlocal', 'escalated_to_mobility', 'l2_slack_consult', 'l1_escalated_to_XXX', 'l2_escalated_to_XXX'"
    }

    dimension: is_cx_escalated_to_fincrime {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_fincrime = true ;;
      description: "Tickets Escalated by CX to Fincrime. These tags are considered as a CX Escalation to FinCrime: 'escalate_to_kyc'"
    }

    dimension: is_cx_escalated_to_fintech {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_fintech = true ;;
      description: "Tickets Escalated by CX to Fintech. These tags are considered as a CX Escalation to FinCrime: 'escalated_to_fintech'"
    }

    dimension: is_cx_escalated_to_ex {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_ex = true ;;
      description: "Tickets Escalated by CX to Employee Experience. These tags are considered as a CX Escalation to EX/HRX: 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', l2_escalated_to_hrx'"
    }

    dimension: is_cx_escalated_to_sales {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_sales = true ;;
      description: "Tickets Escalated by CX to Sales. These tags are considered as a CX Escalation to Sales: 'escalate_to_sales'"
    }

    dimension: is_cx_escalated_to_csm {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_csm = true ;;
      description: "Tickets Escalated by CX to CSM. These tags are considered as a CX Escalation to CSM: 'escalate_to_csm', 'sent_to_csm'"
    }

    dimension: is_cx_escalated_to_payroll {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_payroll = true ;;
      description: "Tickets Escalated by CX to Payroll Managers. These tags are considered as a CX Escalation to Payroll: 'escalated_to_payroll', 'l2_escalated_to_payroll'"
    }

    dimension: is_cx_escalated_to_techops {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_techops = true ;;
      description: "Tickets Escalated by CX to TechOps . These tags are considered as a CX Escalation to Techops: 'escalated_to_techops'"
    }

    dimension: is_cx_escalated_to_jira {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_jira = true ;;
      description: "Tickets Escalated by CX through JIRA.These tags are considered as a CX Escalation to JIRA: 'jira_escalated', 'jira_update', 'jira_assignee_updated', 'jira_created', 'jira_solved', 'jira_in_progress'"
    }

    dimension: is_cx_escalated_to_dlocal {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_dlocal = true ;;
      description: "Tickets Escalated by CX to dlocal.These tags are considered as a CX Escalation to dlocal: 'pop_request_dlocal'"
    }

    dimension: is_cx_escalated_to_mobility {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_mobility = true ;;
      description: "Tickets Escalated by CX to Mobility. These tags are considered as a CX Escalation to mobility: 'escalated_to_mobility', 'l2_escalated_to_mobility'"
    }

    dimension: is_cx_escalated_to_slack {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.has_tag_l2_slack_consult ;;
      description: "Tickets Escalated by CX to Slack Consult (HRX/PRM). Tickets that have these tags combination are considered as a CX Escalation to Slack(HRX/PRM): they have the tag 'l2_slack_consult' but do not have any of these: 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', l2_escalated_to_hrx'"
    }


    dimension: is_norah_escalated_by_cx {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.IS_CX_ESCALATED = true and ${TABLE}.is_norah ;;
      description: "Norah Tickets Escalated by CX to any team. These tags are considered as a CX Norah Escalation to another team: 'norah' & any of the following: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'pop_request_dlocal', 'escalated_to_mobility'"
    }

    dimension: is_cx_escalated_l1_to_l2 {
      label: " Is CX Escalated to L2"
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_external_teams = true ;;
      description: "Tickets Escalated by CX to L2. These tags are considered as a L2 Escalation: 'escalated_to_payroll', 'escalated_to_employee_exp', 'jira_escalated', 'jira_update', 'jira_assignee_updated', 'jira_created', 'jira_solved', 'jira_in_progress', 'escalated_to_mobility', 'escalated_to_fintech', 'l2_slack_consult', 'l1_escalated_to_XXX', 'l2_escalated_to_XXX', 'escalate_to_kyc',
      'escalate_to_emp_exp', 'sent_to_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', pop_request_dlocal'
      - Escalations within CX teams are not considered in this metric"
    }

    dimension: is_norah {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.is_norah = true and ${TABLE}.is_client_pod is null;;
      description: "Tickets Fwd to Norah Help Desk in ZD. These tags are considered as a Norah ticket: 'norah' and doesnt have 'client_pod_1', 'client_pod_2', 'client_pod_3', 'client_pod_4'"
    }

# dimension: is_tagged_email_ticket {
#   group_label: "CX Dimensions"
#   type: yesno
#   sql: ${TABLE}.is_tagged_email_ticket = true ;;
#   description: "Tickets with these tags : 'email_ticket'"
# }

# dimension: is_csm_email {
#   group_label: "CX Dimensions"
#   type: yesno
#   sql: ${TABLE}.is_csm_email = true ;;
#   description: "Tickets Fwd to Norah Help Desk in ZD.These tags are considered as a CSM email ticket: 'csm_email'"
# }

# dimension: is_csm_email_to_norah {
#   group_label: "CX Dimensions"
#   type: yesno
#   sql: ${TABLE}.is_csm_email = true and ${TABLE}.is_norah = true  ;;
#   description: "Tickets Fwd to Norah Help Desk in ZD. These tags are considered as a CSM Email to Norah ticket: 'csm_email' & 'norah', & when sent to groups in ('Norah', 'Employee Experience L1', 'Support L1') is considered as fwded to Norah Help Desk"
# }

# dimension: is_csm_email_to_norah_ex1 {
#   group_label: "CX Dimensions"
#   type: yesno
#   hidden:  yes
#   sql:${TABLE}.is_csm_email = true and ${TABLE}.is_norah = true  ;;
#   description: "Tickets Fwd to Norah EX Help Desk in ZD. These tags are considered as a CSM Email to Norah ticket: 'csm_email' & 'norah', & when sent to groups in ('Employee Experience L1') is considered as fwded to HRX/EX Help Desk"
# }

# dimension: is_slack_norah {
#   group_label: "CX Dimensions"
#   type: yesno
#   sql: ${TABLE}.is_slack_norah = true ;;
#   description: "Tickets Fwd to Norah from Slak into ZD. These tags are considered as a CSM Email to Norah ticket: 'halp'"
# }

# dimension: is_csm_owned{
#   group_label: "CX Dimensions"
#   type: yesno
#   hidden:  yes
#   sql: ${TABLE}.is_csm_email" = true ;;
#   description: "CSM owned Tickets Fwd to Norah in ZD. These tags are considered as a CSM ticket: 'csm_email', & when sent to groups in ('Norah', 'Employee Experience L1', 'Support L1') is considered as CSM owned Tickets Fwded to Norah in ZD"
# }

# dimension: is_norah_spam {
#   type: yesno
#   sql: ${TABLE}.is_norah_spam = true ;;
#   description: "Flag for Tickets with norahspm tag. These tags are considered as a CSM ticket: 'norahspm'"
# }


    ##############################################################
    #          DIMENSIONS FOR CX      #
    ##############################################################

    dimension: is_jira_active {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.is_jira_active ;;
      description: "True if JIRA linked ticket is active"
    }

    dimension: custom_issue_type {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.issue_type ;;
      description: "Issue Type defined in Ticket"
    }

    dimension: manual_kyc_root_cause {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.manual_kyc_root_cause ;;
      description: "KYC Root Cause"
    }

    dimension: country {
      label: "Requester Country"
      group_label: "Country"
      type: string
      sql: ${TABLE}.requester_country ;;
      description: "Country Defined in Ticket"
    }

    dimension: new_kyc_request_root_cause {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.new_kyc_request_root_cause ;;
      description: "New KYC Root Cause"
    }

    dimension: sunshine_user_id {
      group_label: "CX Dimensions"
      type: number
      sql: ${TABLE}.sunshine_user_id ;;
      description: "Identifier for Sunshine user"
    }

    dimension: sunshine_conversation_id {
      group_label: "CX Dimensions"
      type: number
      sql: ${TABLE}.sunshine_conversation_id ;;
      description: "Identifier for Sunshine conversation"
    }

    ##############

    dimension: escalator_name {
      group_label: "Escalator"
      type: string
      sql: ${TABLE}.escalator_name ;;
      description: "Agent who Escalated the ticket"
    }

    dimension: escalator_team_lead {
      group_label: "Escalator"
      type: string
      sql: ${TABLE}.escalator_team_lead ;;
      description: "Escalators' Team"
    }

    dimension: escalator_pod {
      group_label: "Escalator"
      type: string
      sql: ${TABLE}.escalator_pod ;;
      description: "Escalators' POD"
    }

    dimension: escalator_age {
      group_label: "Escalator"
      type: string
      sql: ${TABLE}.escalator_age ;;
      description: "Age of Agent who Escalated the ticket"
    }

    dimension_group: escalator_cohort {
      group_label: "Escalator"
      type: time
      sql: ${TABLE}.escalator_cohort ;;
      description: "Escalators' Onboarding CX Cohort"
    }

    dimension_group: escalator_cohort_starting_flag {
      group_label: "Escalator"
      type: time
      sql: ${TABLE}.escalator_cohort_starting_flag ;;
      description: "Time when agents' cohort training period ends"
    }

    dimension_group: escalator_cohort_week_number {
      group_label: "Escalator"
      type: duration
      intervals: [week]
      sql_start: ${escalator_cohort_starting_flag_raw};;
      sql_end: ${created_raw};;
      description: "The week age between the Agent finished Oboarding and the tickets creation"
    }

    dimension: escalator_cohort_flag {
      group_label: "Escalator"
      type: yesno
      sql: ${TABLE}.escalator_cohort_flag ;;
      description: "Custom Filter to capture tickets escalated by agent once the cohort training period ends."
    }

    dimension: opening_team_identity {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.opening_team_identity ;;
      description: "Opening team identity field"
    }

    dimension: what_is_your_request_or_inquiry_related_to_ {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.what_is_your_request_or_inquiry_related_to ;;
      description: "Custom Field named 'what is your request or inquiry related to?'"
    }

    dimension: what_is_the_target_pod {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.what_is_the_target_pod ;;
      description: "Custom Field named 'What is the Target POD?'. Indicates agent requested to transfer the ticket to this POD"
    }

    dimension: why_did_the_user_reach_out {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.why_did_the_user_reach_out ;;
      description: "Custom Field named 'why did the user reach out?'"
    }

    dimension: zd_profile_type {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.zd_profile_type ;;
      description: "Enduser profile tag assigned in ticket"
    }

    dimension: agent_who_first_solved {
      group_label: "First Solve"
      type: string
      sql: ${TABLE}.first_solver_name ;;
      description: "The 1st assignee who resolved the ticket"
    }

    dimension: first_ever_assignee_name {
      group_label: "First Assignee"
      type: string
      sql: ${TABLE}.first_assignee_name ;;
      description: "The 1st ever assignee to the ticket"
    }

    dimension: proactive_call_assignee_name {
      group_label: "CX Dimensions"
      type: string
      sql: ${TABLE}.first_proactive_call_assignee_name ;;
      description: "The assignee at the time that the proactive call tag was added"
    }

    dimension: first_assignee_support_team_lead {
      group_label: "First Assignee"
      type: string
      sql: ${TABLE}.first_assignee_support_team_lead ;;
      description: "CX Agents' Support Team"
    }

    dimension: first_assignee_pod_affiliation {
      group_label: "First Assignee"
      type: string
      sql: ${TABLE}.first_assignee_pod_affiliation ;;
      description: "CX Agents' POD Team"
    }

    dimension: first_assignee_age {
      group_label: "First Assignee"
      type: string
      sql: ${TABLE}.first_assignee_age ;;
      description: "CX Agents' Age in Team"
    }

    dimension_group: first_assignee_cohort {
      group_label: "First Assignee"
      type: time
      sql: ${TABLE}.first_assignee_cohort ;;
      description: "CX Agents Onboarding Cohort"
    }

    dimension_group: first_assignee_cohort_starting_flag {
      group_label: "First Assignee"
      type: time
      hidden:yes
      sql: ${TABLE}.first_assignee_cohort_starting_flag ;;
      description: "Time when agents' cohort training period ends"
    }

    dimension: first_assignee_cohort_flag {
      group_label: "First Assignee"
      type: yesno
      sql:  case
              when ${TABLE}.first_assignee_cohort_starting_flag < ${tickets.created_raw}  then 'true'
              else 'false'
          end;;
      description: "Custom Filter to capture tickets handled by agent once the cohort training period ends"
    }

    dimension_group: first_assignee_cohort_week_number {
      group_label: "First Assignee"
      type: duration
      intervals: [week]
      sql_start: ${first_assignee_cohort_starting_flag_raw};;
      sql_end: ${tickets.created_raw};;
      description: "The week age between the Agent finished Oboarding and the tickets creation"
    }

    dimension: sf_tier {
      label: "SF Tier Tag"
      group_label: "Salesforce"
      type: string
      sql: ${TABLE}.sf_tier ;;
      description: "Salesforce tier tag in ticket"
    }

    dimension: sf_team_size {
      label: "SF Size Tag"
      group_label: "Salesforce"
      type: string
      sql: ${TABLE}.sf_team_size ;;
      description: "Salesforce Team Size tag in ticket"
    }

    dimension: time_from_created_to_now_business_hours {
      type: number
      sql: ${TABLE}.time_from_created_to_now_business_hours ;;
      group_label: "HRX dimensions"
      value_format_name: duration_hours
      description: "Time in business hours (weekends excluded) from created to now."
    }


    dimension: time_from_created_to_now_hours {
      type: number
      sql: ${TABLE}.time_from_created_to_now_hours ;;
      group_label: "HRX dimensions"
      value_format_name: duration_hours
      description: "Time in hours from created to now."
    }

    dimension: hrx_form_was_manager_involved {
      type: yesno
      group_label: "HRX dimensions"
      label: "HRX Form - Manager Involved?"
      sql: ${TABLE}.was_manager_involved ;;
      description: "Flag if manager was involved."
    }

    dimension: hrx_form_why_was_sla_breached {
      type: string
      group_label: "HRX dimensions"
      label: "HRX Form - Why was SLA breached?"
      sql: ${TABLE}.hrx_form_why_was_sla_breached ;;
      description: "Dropdown indicating reason for breach."
    }

    dimension: hrx_form_sla_breached_explain_what_happened {
      type: string
      group_label: "HRX dimensions"
      label: "HRX Form - Briefly explain what happened"
      sql: ${TABLE}.hrx_form_sla_breached_explain_what_happened ;;
      description: "Freetext to explain what happened."
    }

    dimension: has_proactive_call_incident {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.has_proactive_call_incident = true;;
      description: "True if tickets have the following tags: call_suggested_7days, call_suggested_ai_sentiment, call_suggested_onboarding, call_suggested_multiple_reopens, call_suggested_multiple_reassignments, call_suggested_callme"
    }

    dimension: has_tags_user_non_responsive {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.tags_non_responsive = true;;
      description: "True if tickets have the following tags: 'other__user_is_non-responsive_from_the_initial_message'"
    }

    dimension: has_tags_escalated_from_support {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.tags_escalated_from_support = true;;
      description: "True if tickets have the following tags: escalated_from_support."
    }

    dimension: has_tags_deescalated_to_support {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.tags_deescalate_to_support = true;;
      description: "True if tickets have the following tags: deescalate_to_support."
    }

    dimension: has_tags_l2_misescalated {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.tags_l2_misescalated = true;;
      description: "True if tickets have the following tags: 'l2_misescalated', 'l2_marked_incorrect_level_raise'"
    }

    dimension: has_tags_l2_confirmed{
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.tags_l2_confirmed = true;;
      description: "True if tickets have the following tags: l2_confirmed."
    }

    # dimension: has_tags_frt_is_breached{
    #   label: "Is FRT Breached? - SoP v2"
    #   group_label: "DEPRECATED SLAS"
    #   type: yesno
    #   sql: ${TABLE}.tags_frt_is_breached = true;;
    #   description: "True if tickets have the following tags: frt_is_breached, notify_control_1."
    # }

    dimension: has_tags_escalated_to_phone_support{
      label: "Is Escalated to Phone Support"
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.tags_escalated_to_phone_support = true;;
      description: "True if tickets have the following tags: escalated_to_phone_support."
    }

    dimension: has_tags_2fa_call_back{
      label: "Is Tagged with 2FA Call Back?"
      group_label: "Tags"
      type: yesno
      sql: ${TABLE}.tags_2fa_call_back = true;;
      description: "True if tickets have the following tags: 2fa-call-back."
    }

    dimension: has_tags_enterprise{
      label: "Is Tagged enterprise?"
      group_label: "Tags"
      type: yesno
      sql: ${TABLE}.tags_enterprise = true;;
      description: "True if tickets have the following tags: enterprise."
    }

    dimension: ih_reason_coaching_opportunity{
      group_label: "CX Dimensions"
      label: "IH reason - coaching opportunity"
      type: string
      sql: ${TABLE}.ih_reason_coaching_opportunity;;
      description: "Custom Categories created for Tickets that have any of the following Coaching Opportunity tags:
      'escalation_requests__unnecessary_escalation__unclear_request' => 'Escalation - Unclear request'
      'escalation_requests__unnecessary_escalation__lack_of_investigation' => 'Escalation - Lack of investigation'
      'escalation_requests__unnecessary_escalation__information_available_-_no_escalation_needed' => 'Escalation - Information available - no escalation needed'
      'escalation_requests__necessary_escalation__information_available_-_incorrect_l2' => 'Escalation - Information available - incorrect L2'
      'assistance_requests__unnecessary_assistance__unclear_request' => 'Assistance - Unclear request'
      'assistance_requests__unnecessary_assistance__lack_of_investigation' => 'Assistance -  Lack of investigation'
      'assistance_requests__unnecessary_assistance__information_available' => 'Assistance - Information available'"
    }

    dimension: ih_reason_enablement_opportunity{
      group_label: "CX Dimensions"
      label: "IH reason - enablement opportunity"
      type: string
      sql: ${TABLE}.ih_reason_enablement_opportunity;;
      description: "Custom Categories created for Tickets that have any of the following Enablement Opportunity tags:
      'escalation_requests__unnecessary_escalation__spekit_-_missing/unclear_info' => 'Escalation  - Spekit - missing/unclear info'
      'escalation_requests__necessary_escalation__l2_process_not_documented' => 'Escalation - L2 process not documented'
      'escalation_requests__necessary_escalation__ckb_-_unclear/missing_information' => 'Escalation - CKB - unclear/missing info'
      'assistance_requests__necessary_assistance__spekit_-_missing/unclear_info' => 'Assistance - Spekit - missing/unnecessary info'
      'assistance_requests__necessary_assistance__ckb_-_missing/unclear_info' => 'Assistance - CKB - unclear/missing info'
      'assistance_requests__necessary_assistance__no_defined_process' => 'Assistance - no defined process '"
    }

    dimension: incorrect_level_raise_reason{
      label: "Incorrect Level 1 Raise Reason"
      group_label: "Escalations"
      type: string
      sql: ${TABLE}.incorrect_level_raise_reason;;
      description: "Custom Categories created for Tickets that have any of the following Incorrect Level Raise tags:
      'deescalate_to_support_incorrect_country', 'l1_incorrect_level_raise_incorrect_country' => 'Country'
      'deescalate_to_support_incorrect_missing_info', 'l1_incorrect_level_raise_incorrect_missing_info' => 'Missing Info'
      'deescalate_to_support_incorrect_l2', 'l1_incorrect_level_raise_incorrect_l2' => 'Incorrect L2'
      'deescalate_to_support_info_available', 'l1_incorrect_level_raise_info_available' =>'Info Available'"
    }

    # dimension: long_process_category{
    #   group_label: "OPS Long Process"
    #   label: "Long Process Category"
    #   type: string
    #   sql: ${TABLE}.long_process_category;;
    #   description: "Custom Categories created for Tickets that have any of the following conditions:
    #       when t.group_id = '5788425565329' then 'Credit Control Client Chasers'
    #       when t.group_id = '1900001077433' and tg.tags_fintech_rfi = true then 'RFIs'
    #       when t.group_id = '19609455137297' then 'Mobility Sales Processes'
    #       when t.group_id = '10029852602001' and tg.tags_tax_advice_marketplace = true then 'Tax Advisor Requests'
    #       when tg.tags_outbound_ticket = true then 'Outbound'
    #       when req.email like '%people20%' or req.email like '%goglobalgeo%' or req.email like '%lemonde-apres%' then 'Partner operation with (GoGlobal,LMA, captal)'
    #       when req.email like '%Automation for Jira%' and leg.last_group_category_ever = 'CSM Scale' then 'Terminations - Scale'
    #       when tia.tag_jira_escalated_at is not null and leg.last_group_category_ever = 'CSM Scale' then 'Scale - JIRA Escalations'
    #       when tg.tags_auto_comms_termination_client = true then 'Terminations'
    #       when tg.tags_employee_onboarding = true or tg.tags_eor_onboarding_2 = true  then 'Onboarding'
    #       when tg.tags_inbound_mobility = true or tg.tags_outbound_mobility = true  then 'On Going Visa Comms'
    #       when tg.tags_pay_in_notifications = true or tg.tags_pay_in_overdue_invoices = true  then 'Client Reconciliations'
    #       when tg.tags_document_dropoff = true then 'Document Dropoff'
    #       when tg.tags_multi_country_l1_ticket = true then 'Multi Country tickets'
    #       when tg.tag_cx_escalated = true then 'Support Escalations'"
    # }
#
    # dimension: long_process_team{
    #   group_label: "OPS Long Process"
    #   label: "Long Process Team"
    #   type: string
    #   sql: ${TABLE}.long_process_team;;
    #   description: "Custom Categories created for Tickets that have any of the following conditions:
    #       when long_process_category = 'Credit Control Client Chasers' then 'Credit Control'
    #       when long_process_category = 'RFIs' then 'FinCrime Ops'
    #       when long_process_category = 'Mobility Sales Processes' then 'Mobility'
    #       when long_process_category = 'Tax Advisor Requests' then 'Sorted'
    #       when long_process_category = 'Outbound' then 'Outbound'
    #       when long_process_category = 'Partner operation with (GoGlobal,LMA, captal)' then 'Scale'
    #       when long_process_category = 'Terminations - Scale' then 'Scale'
    #       when long_process_category = 'Scale - JIRA Escalations' then 'Scale'
    #       when long_process_category = 'Terminations' then 'HRX'
    #       when long_process_category = 'Onboarding' then 'HRX'
    #       when long_process_category = 'On Going Visa Comms' then 'Mobility'
    #       when long_process_category = 'Client Reconciliations' then 'Payment Ops'
    #       when long_process_category = 'Document Dropoff' then 'Payroll'
    #       when long_process_category = 'Multi Country tickets' then 'Support L1'
    #       when long_process_category = 'Support Escalations' then 'Support L1'"
    # }

    dimension: is_this_a_long_process {
      group_label: "Long Process"
      label: "Is Manually Marked as Long Process?"
      type: yesno
      sql: ${TABLE}.is_this_a_long_process;;
      description: "True if the ZD ticket was manually marked by agent as a long process"
    }

    dimension: manual_long_process_category{
      group_label: "Long Process"
      label: "Manual Long Process Category"
      type: string
      sql: ${TABLE}.manual_long_process_category;;
      description: "Long Process Category indicated by Agent"
    }

    dimension: was_incorrectly_escalated {
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.was_incorrectly_escalated;;
      description: "True if the ZD ticket has the following tags: ('deescalate_to_support', 'l1_incorrect_level_raise') or if the JIRA Issue linked to the Zendesk ticket has the following field: corresponding_type_of_this_request = 'Incorrectly Requested'."
    }

    dimension: has_incorrect_level_raise_reason {
      group_label: "Escalations"
      type: yesno
      sql: ${incorrect_level_raise_reason} is not null;;
      description: "True if Ticket has any of the following Internal Help tags: 'Escalation  - Spekit - missing/unclear info', 'Escalation - L2 process not documented', 'Escalation - CKB - unclear/missing info', 'Assistance - Spekit - missing/unnecessary info', 'Assistance - CKB - unclear/missing info', 'Assistance - no defined process '."
    }


    dimension: is_on_hold_with_jira_escalated_closed {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.zd_on_hold_with_jira_escalated_already_closed;;
      description: "True if the ZD Ticket is on 'Hold' Status & all its JIRA linked issues are already in 'Closed' status"
    }

    dimension: is_chat_abandoned_by_enduser_after_5m_rt {
      label: "End-User Abandoned chat after Waiting 5m "
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.enduser_abandoned_after_5m_frt;;
      description: "True if the agent took more than 5 minutes to give the first response and then the enduser doesnt reply back/has left the session. ZD Ticket has the tag: 'other__user_is_non-responsive_from_the_initial_message' and first response is higher than 5 minutes"
    }

    dimension: has_tag_l2_slack_consult {
      group_label: "Tags"
      label: "Has l2_slack_consult Tag?"
      type: yesno
      sql: ${TABLE}.has_tag_l2_slack_consult ;;
      description: "Is true if ticket has the l2_slack_consult tag."
    }

    dimension: has_autoclosed_tag {
      group_label: "Tags"
      label: "Has Autoclosed Tag?"
      type: yesno
      sql: ${TABLE}.has_autoclosed_tag ;;
      description: "Is true if ticket has any of the autoclosed tags ('alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed')."
    }

    dimension: has_ai_sentiment_tag {
      group_label: "Tags"
      label: "Has AI-Sentiment Tag?"
      type: yesno
      sql: ${TABLE}.has_ai_sentiment_tag ;;
      description: "Is true if ticket has the tag: 'ai-sentiment'. Business Owner: Albert Luque"
    }

    dimension: has_negative_sentiment_tag {
      group_label: "Tags"
      label: "Has AI Negative Sentiment Tag?"
      type: yesno
      sql: ${TABLE}.has_negative_sentiment_tag ;;
      description: "Is true if ticket has the tag: 'negative_sentiment'. Business Owner: Albert Luque"
    }

    dimension: has_smb_pooled_scale_tag {
      group_label: "Tags"
      label: "Has smb_-_pooled_scale Tag?"
      type: yesno
      sql: ${TABLE}.has_smb_pooled_scale_tag ;;
      description: "Is true if ticket has these tags ('smb_-_pooled_scale')."
    }

    dimension: has_pooled_scale_tx_to_support_tag {
      group_label: "Tags"
      label: "Has pooled_scale_tx_to_support Tag?"
      type: yesno
      sql: ${TABLE}.has_pooled_scale_tx_to_support_tag ;;
      description: "Is true if ticket has these tags ('pooled_scale_tx_to_support')."
    }

    dimension: has_smb_tag {
      group_label: "Tags"
      label: "Has smb Tag?"
      type: yesno
      sql: ${TABLE}.has_smb_tag ;;
      description: "Is true if ticket has these tags ('smb')."
    }

    dimension: has_l1_voice_mail_tag {
      group_label: "Tags"
      label: "Has Voicemail Callback Tag?"
      type: yesno
      sql: ${TABLE}.has_l1_voice_mail_tag ;;
      description: "Is true if ticket has these tags ('l1_voice_mail')."
    }

    dimension: has_scheduled_call_tag {
      group_label: "Tags"
      label: "Has Scheduled Call Tag?"
      type: yesno
      sql: ${TABLE}.has_scheduled_call_tag ;;
      description: "Is true if ticket has these tags ('scheduled_call')."
    }

    dimension: has_cx_transfer_to_another_pod_tag {
      group_label: "Tags"
      label: "Has CX Transfer to Another POD Tag?"
      type: yesno
      sql: ${TABLE}.has_cx_transfer_to_another_pod_tag ;;
      description: "Is true if ticket has any tag starting like this:('cx_transfer_to_')."
    }

    dimension: requester_previous_ticket_id {
      group_label: "Requester Previous Ticket"
      label: "Requester Previous Ticket ID"
      type: string
      sql: ${TABLE}.requester_previous_ticket_id ;;
      html: <img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }} ;;
      link: {
        label: "Zendesk Ticket"
        url: "https://letsdeel.zendesk.com/agent/tickets/{{ value }}"
        icon_url: "https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico"
      }
      description: "Indicates the Requesters' previous Ticket ID"
    }

    dimension_group: requester_previous_ticket_created_at {
      group_label: "Requester Previous Ticket"
      label: "Requester Previous Ticket Created At"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        minute30,
        date,
        week,
        week_of_year,
        month,
        quarter,
        year,
        hour_of_day,
        day_of_week,
        day_of_month,
        month_name
      ]
      sql: ${TABLE}.requester_previous_ticket_created_at ;;
      description: "This dimension represents the timestamp when requesters' previous ticket was created. It provides information about the exact date and time an issue was initially reported or registered within the system. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue creation over different time intervals and identifying any patterns or trends in issue creation over time."
    }

    dimension: requester_previous_ticket_has_autoclosed_tag {
      group_label: "Requester Previous Ticket"
      label: "Previous Ticket Has Autoclosed Tag?"
      type: yesno
      sql: ${TABLE}.requester_previous_ticket_has_autoclosed_tag ;;
      description: "Is true if requesters' previous ticket has any of the autoclosed tags ('alicia_auto_closed', 'ex_email_auto_closed', 'email_auto_closed', 'closed_thread_auto_closed', 'non-monitored_notification', 'gabriella_auto_closed')."
    }

    dimension: requester_previous_ticket_recipient {
      group_label: "Requester Previous Ticket"
      label: "Requester Previous Ticket Recipient"
      type: string
      sql: ${TABLE}.requester_previous_ticket_recipient ;;
      description: "Indicates the Requesters' previous Ticket Recipient"
    }

    dimension: is_call_successful {
      label: "Is Call Successful (CX Voice)?"
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.is_call_successful ;;
      description: "Is true if a call was registered for this ticket"
    }

    dimension: num_days_flagged_by_falcon {
      label: "Number of days flagged by Falcon"
      group_label: "Falcon"
      type: number
      sql: ${TABLE}.num_days_flagged_by_falcon ;;
      description: "Number of days that the ticket has been flagged by Falcon. This means that the ticket has been unactioned for this many days, despite being raised in Falcon."
    }

    dimension_group: first_assigned_at {
      label: "First Assigned"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
      ]
      sql: ${TABLE}.first_assigned_at ;;
      description: "Timestamp when the ticket was first assigned to an agent"
    }

    dimension: handlings {
      label: "Number of Handlings"
      group_label: "Assignments and Handlings"
      type: number
      sql: ${TABLE}.handlings ;;
      description: "Number of handlings that have taken place on the ticket. A handling takes into account status and assignee changes."
    }

    dimension: assignments {
      label: "Number of Assignments"
      group_label: "Assignments and Handlings"
      type: number
      sql: ${TABLE}.assignments ;;
      description: "Number of assignments on the ticket, including the first one. Agents can be assigned multiple times so this can be higher than the number of assigned agents."
    }

    dimension: distinct_assignees {
      label: "Number of Distinct Assignees"
      group_label: "Assignments and Handlings"
      type: number
      sql: ${TABLE}.distinct_assignees ;;
      description: "Number of distinct assignees who have been assigned to the ticket."
    }

#}

  }
