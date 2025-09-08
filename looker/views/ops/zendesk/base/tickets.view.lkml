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

    dimension: deel_organization_id {
      group_label: "IDs"
      type: number
      sql: ${TABLE}.deel_organization_id ;;
      description: "Unique Deel ID of the org linked to the ticket. formed using the organization of the requester, or linked to the ticket."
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

    dimension: root_ticket_id {
      group_label: "IDs"
      type: string
      sql: ${TABLE}.root_ticket_id  ;;
      html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
      description: "Hyperlink to Zendesk Ticket UI"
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


    ######## ROOT CAUSES ############
    #################################
    ##### Zendesk RC - Original field | Owner: @steven.underwood | Source: Sourced directly from Zendesk Customfield. Agents can update the AI-assigned root cause in the Zendesk UI.

    dimension: zd_rc_0 {
      label: "Root Cause - Support"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.zd_rc_0 ;;
      description: "L1 Support assignes a root cause to identify and address the underlying issues related to the ticket. Field Name in ZD is Root Cause - Support*"
    }

    dimension: zd_rc_0_domain {
      label: "Root Cause - Domain"
      group_label: "Root Cause"
      type: string
      sql: case
              when ${TABLE}.zd_rc_0_domain = '' then null
              else ${TABLE}.zd_rc_0_domain
            end;;
      description: "Domain linked to the root cause to identify and address the underlying issues related to the ticket. Owner: @steven.underwood | Source: Zendesk object that stores the RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team"
    }


    dimension: zd_rc_0_product_team {
      label: "Root Cause - Product Team"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.zd_rc_0_product_team ;;
      description: "Product Team linked to the domain & root cause to identify and address the underlying issues related to the ticket. Owner: @steven.underwood | Source: Zendesk object that stores the RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team"
    }

    dimension: zd_rc_0_product_vertical {
      label: "Root Cause - Product Vertical"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.zd_rc_0_product_vertical ;;
      description: "Product vertical area linked to root cause to identify and address the underlying issues related to the ticket. Owner: @steven.underwood | Source: Zendesk object that stores the RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team"
    }

    dimension: product_area {
      label: "Root Cause - Product Area"
      group_label: "Root Cause"
      type: string
      sql:${TABLE}.product_area;;
      description: "Product Area Customfield linked to Ticket Root Cause inside the ZD UI"
    }

  ###### Zendesk RC - New App Selector

    dimension: zd_rc_from_new_app_0 {
      label: "Root Cause (New App) - Support"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.zd_rc_from_new_app_0 ;;
      description: "L1 Support assigns a root cause using the new app interface to identify and address underlying ticket issues. Field source: Zendesk RC - New App for Root Cause Selection."
    }

    dimension: zd_rc_from_new_app_0_domain {
      label: "Root Cause (New App) - Domain"
      group_label: "Root Cause"
      type: string
      sql: CASE
            WHEN ${TABLE}.zd_rc_from_new_app_0_domain = '' THEN NULL
            ELSE ${TABLE}.zd_rc_from_new_app_0_domain
         END ;;
      description: "Domain linked to the root cause selected via the new app. Owner: @steven.underwood | Source: Zendesk RC - New App (RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team)."
    }

    dimension: zd_rc_from_new_app_0_product_team {
      label: "Root Cause (New App) - Product Team"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.zd_rc_from_new_app_0_product_team ;;
      description: "Product Team associated with the domain/root cause from the new app selection. Owner: @steven.underwood | Source: Zendesk RC - New App (RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team)."
    }

    dimension: zd_rc_from_new_app_0_product_vertical {
      label: "Root Cause (New App) - Product Vertical"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.zd_rc_from_new_app_0_product_vertical ;;
      description: "Product vertical tied to the root cause selected in the new app. Owner: @steven.underwood | Source: Zendesk RC - New App (RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team)."
    }

   ##### Zendesk RC - DS Assigned RC (3) | Owner: @andrejs.delmans | Source: ML/AI model assigns a RC to ZD CX Agent conversations every 2 hours -- to be revamped

    dimension: ds_zd_rc_3 {
      label: "Root Cause (AI) - Support"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.ds_zd_rc_3 ;;
      description: "Root cause automatically assigned by an ML/AI model to Zendesk CX Agent conversations every 2 hours. Owner: @andrejs.delmans | Source: ML/AI model assigns a RC to ZD CX Agent conversations every 2 hours -- to be revamped."
    }

    dimension: ds_zd_rc_3_domain {
      label: "Root Cause (AI) - Domain"
      group_label: "Root Cause"
      type: string
      sql: CASE
            WHEN ${TABLE}.ds_zd_rc_3_domain = '' THEN NULL
            ELSE ${TABLE}.ds_zd_rc_3_domain
         END ;;
      description: "Domain linked to the ML-assigned root cause. Owner: @andrejs.delmans | Source: ML/AI model assigns a RC to ZD CX Agent conversations every 2 hours -- to be revamped."
    }

    dimension: ds_zd_rc_3_product_team {
      label: "Root Cause (AI) - Product Team"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.ds_zd_rc_3_product_team ;;
      description: "Product Team associated with the domain/root cause predicted by ML/AI. Owner: @andrejs.delmans | Source: ML/AI model assigns a RC to ZD CX Agent conversations every 2 hours -- to be revamped."
    }

    dimension: ds_zd_rc_3_product_vertical {
      label: "Root Cause (AI) - Product Vertical"
      group_label: "Root Cause"
      type: string
      sql: ${TABLE}.ds_zd_rc_3_product_vertical ;;
      description: "Product vertical associated with the ML-assigned root cause. Owner: @andrejs.delmans | Source: ML/AI model assigns a RC to ZD CX Agent conversations every 2 hours -- to be revamped."
    }

  ######-- Zendesk RC - DS Summary (1) | Owner: @rhys.thompson | Source: Uses raw Zendesk ticket transcripts between end-users & agents to generate summaries and itemized lists of issues via OpenAI. Serves as the data source for contextual_tagging(2).

  dimension: ds_zd_rc_summary_1 {
    label: "(1) Summary AI"
    group_label: "Root Cause Summary AI"
    type: string
    sql: ${TABLE}.ds_zd_rc_summary_1 ;;
    description: "OpenAI generated summary of the issues discussed in the ticket. This is automatically performed for all Support zendesk tickets, as opposed to agent triggered AI summary. Owner: @rhys.thompson | Source: Uses raw Zendesk ticket transcripts between end-users & agents to generate summaries and itemized lists of issues via OpenAI."
  }

  dimension: ds_zd_rc_itemised_1 {
    label: "(1) Summary Itemised AI"
    group_label: "Root Cause Summary AI"
    type: string
    sql: ${TABLE}.ds_zd_rc_itemised_1 ;;
    description: "OpenAI generated detailed breakdown of the issues discussed in the ticket. This is automatically performed for all Support zendesk tickets, as opposed to agent triggered AI summary. Owner: @rhys.thompson | Source: Uses raw Zendesk ticket transcripts between end-users & agents to generate summaries and itemized lists of issues via OpenAI."
  }

  #####-- Zendesk RC - DS Contextual Summary (2)| Owner: @rhys.thompson | Source: Extracts the contextual root causes from the summaries in stg_ds_zd_summary_1 (1)

  dimension: ds_zd_rc_contextual_category_2 {
    label: "(2) Category AI"
    group_label: "Root Cause Summary AI"
    type: string
    sql: ${TABLE}.ds_zd_rc_contextual_category_2 ;;
    description: "Contextual root cause category inferred from Zendesk agent transcripts. Do not come from a predefined list, rather represent recurrent themes in conversations.
    Owner: @rhys.thompson
    Model Rationale: Provides model-inferred issue categories to evaluate consistency with agent tagging."
  }

  dimension: ds_zd_rc_contextual_subcategory_2 {
    label: "(2) Subcategory AI"
    group_label: "Root Cause Summary AI"
    type: string
    sql: ${TABLE}.ds_zd_rc_contextual_subcategory_2 ;;
    description: "Subcategory of contextual RC inferred from Zendesk agent transcripts. Do not come from a predefined list, rather represent recurrent themes in conversations.
    Owner: @rhys.thompson
    Model Rationale: Offers more granular model-based classification for advanced analysis."
  }

  dimension: ds_zd_rc_contextual_summary_2 {
    label: "(2) Summary AI"
    group_label: "Root Cause Summary AI"
    type: string
    sql: ${TABLE}.ds_zd_rc_contextual_summary_2 ;;
    description: "Natural language summary of the contextual root cause (ZD). Do not come from a predefined list, rather represent recurrent themes in conversations.
    Owner: @rhys.thompson
    Model Rationale: Used for qualitative review of model inference; may also be shown in internal tools or dashboards."
  }

  dimension: ds_zd_rc_contextual_top_issues_2 {
    label: "(2) Top Issues AI"
    group_label: "Root Cause Summary AI"
    type: string
    sql: ${TABLE}.ds_zd_rc_contextual_top_issues_2 ;;
    description: "Top issues identified by contextual tagging in Zendesk ticket data.
    Owner: @rhys.thompson
    Model Rationale: Identifies themes within tickets to support proactive issue detection."
  }

  #######-- Zendesk App -Embedded AI in ZD UI

  dimension: ai_urgency_check {
    label: "AI Urgency Check"
    group_label: "Urgency AI"
    type: yesno
    sql: ${TABLE}.ai_urgency_check;;
    description: "Field to indicate whether the Support AI flagged a ticket as urgent"
  }

  dimension: ai_urgency_comment_posted {
    label: "Urgency Comment Posted"
    group_label: "Urgency AI"
    type: yesno
    sql: ${TABLE}.ai_urgency_comment_posted;;
    description: "Field to indicate whether the Support AI posted the urgency message in the ticket"
  }

  dimension: ai_urgency_detector_flow {
    label: "Urgency Detector Flow"
    group_label: "Urgency AI"
    type: yesno
    sql: ${TABLE}.ai_urgency_detector_flow;;
    description: "Field to indicate whether the tickets are being checked by the AI to detect the urgency"
  }

  dimension: zd_app_ai_sentiment {
    group_label: "Zendesk AI"
    label: "Agent triggered AI Sentiment"
    type: string
    sql: ${TABLE}.zd_app_ai_sentiment ;;
    description: "AI assigns a sentiment to the customer messages in the conversation. This is a solution deployed by the Apps & Automation team within Zendesk tool itself."
  }

  dimension: zd_app_ai_sentiment_reasoning {
    group_label: "Zendesk AI"
    label: "Agent triggered AI Sentiment Reasoning"
    type: string
    sql: ${TABLE}.zd_app_ai_sentiment_reasoning ;;
    description: "AI assigns a reason for the sentiment it assigned to the customer messages in the conversation. This is a solution deployed by the Apps & Automation team within Zendesk tool itself."
  }

  dimension: zd_app_ai_summary {
    group_label: "Zendesk AI"
    label: "Agent triggered AI Summary"
    type: string
    sql: ${TABLE}.zd_app_ai_summary ;;
    description: "AI summary of the ticket. This is generated upon agents request and provides a summary of the ticket for the agent. This is a solution deployed by the Apps & Automation team within Zendesk tool itself."
  }

  dimension: zd_app_ai_sentiment_comment_count {
    group_label: "Zendesk AI"
    label: "Agent triggered AI Sentiment Comment Count"
    type: number
    sql: ${TABLE}.zd_app_ai_sentiment_comment_count ;;
    description: "Number of customer Comments the AI analyzed to assign a Sentiment to the conversation. This is a solution deployed by the Apps & Automation team within Zendesk tool itself."
  }

  ####################################################################################

  dimension: absorbed_by_level {
    label: " Absorbed by level"
    group_label: "Absorption"
    type: string
    sql: ${TABLE}.absorbed_by_level ;;
    description: "For tickets that start in L1 support, this is the level that absorbs the enquiry. For escalated cases this is either L2, L3 or Scale. For non-escalated cases, it is L1."
  }

    dimension: absorbed_by_group {
      label: " Absorbed by group"
      group_label: "Absorption"
      type: string
      sql: ${TABLE}.absorbed_by_group ;;
      description: "For tickets that start in L1 support, this is the group that absorbs the enquiry. For escalated cases this is either often an L2 or L3 group. For non-escalated cases, it is a L1"
    }

    dimension: timezone {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.timezone ;;
      description: "Core Ops Program linked to the ticket Root Cause"
    }

    dimension: escalated_from_ticket_id {
      group_label: "Escalations to this ticket"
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

    dimension: escalated_ticket_assignee {
      group_label: "[Legacy] Escalations from this ticket"
      type: string
      sql: ${TABLE}.escalated_ticket_assignee ;;
      description: "Indicates the assignee for the side ticket escalation"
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

    dimension: is_submitted_during_employee_onboarding {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.is_submitted_during_employee_onboarding ;;
      description: "Ticket was created between starting employee onboarding and last update of onboarding or onbording completion."
    }

    dimension: mobility_case_link {
      type: string
      group_label: "Mobility"
      sql: ${TABLE}.mobility_case_link ;;
      description: "Link to the mobility case in admin"
      link: {
        url: "{{ mobility_case_link }}"
      }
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


   ######## Intryc QA Evaluations ########

  dimension: intryc_ticket_id {
    label: "Intryc ID"
    group_label: "Intryc Evaluation"
    type: string
    sql: ${TABLE}.intryc_ticket_id ;;
    html: <a href="https://deel.intryc.com/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.getsentify.ai" height=16 width=16> {{ value }}</a> ;;
    description: "Unique identifier for the ticket within the Intryc system. This ID links the last evaluation to the specific ticket that was performed for the ZD ticket"
  }

  dimension: intryc_reviewee_name {
    label: "Reviewee Agent"
    group_label: "Intryc Evaluation"
    type: string
    sql: ${TABLE}.intryc_reviewee_name ;;
    description: "Name of the agent who was reviewed. This field personalizes the evaluation and helps in identifying the individual evaluated."
  }

    dimension: intryc_evaluation_score {
      label: "Intryc Evaluation Score"
      group_label: "Intryc Evaluation"
      type: number
      sql: ${TABLE}.intryc_evaluation_score ;;
      value_format: "0.0%"
      description: "Numerical score given by the evaluator based on the agent's performance. This score is typically based on predefined criteria and categories."
    }

  dimension: worker_type {
    group_label: "» Tickets"
    type: string
    sql: ${TABLE}.worker_type ;;
    description: "Profile Type linked to the Requester ID."
  }

    ######## ESCALATIONS ########

    dimension: escalation_decline_reason {
      label: "Escalation Decline Reason"
      type: string
      group_label: "Escalations to this ticket"
      sql: ${TABLE}.escalation_decline_reason ;;
      description: "Reason why the escalation to this ticket was declined (only filled for escalated tickets)"
    }

    dimension: direct_escalations {
      group_item_label: "Direct Escalations"
      group_label: "Escalations from this ticket"
      type: number
      sql: ${TABLE}.direct_escalations ;;
      description: "Number of escalations made directly from this ticket; including Zendesk and Jira"
    }

    dimension: direct_jira_escalations {
      group_item_label: "Direct Jira Escalations"
      group_label: "Escalations from this ticket"
      type: number
      sql: ${TABLE}.direct_jira_escalations ;;
      description: "Number of Jira escalations made directly from this ticket"
    }

    dimension: direct_zd_escalations {
      group_item_label: "Direct Zendesk Escalations"
      group_label: "Escalations from this ticket"
      type: number
      sql: ${TABLE}.direct_zd_escalations ;;
      description: "Number of Zendesk escalations made directly from this ticket"
    }

    dimension: direct_deescalations {
      group_item_label: "Direct Deescalations"
      group_label: "Deescalations from this ticket"
      type: number
      sql: ${TABLE}.direct_deescalations ;;
      description: "Number of deescalations made directly from this ticket"
    }

    dimension: is_incorrectly_escalated_ticket {
      group_item_label: "Is Incorrectly Escalated?"
      group_label: "Escalations to this ticket"
      type: yesno
      sql: ${TABLE}.is_incorrectly_escalated_ticket ;;
      description: "True if this ticket was incorrectly escalated"
    }

    dimension: escalated_to_group_list {
      group_item_label: "Escalated to Group List"
      group_label: "Escalations from this ticket"
      type: string
      sql: ${TABLE}.escalated_to_group_list ;;
      description: "List of distinct groups that this ticket is escalated to. If there was a deescalation, this could be an L1 group."
    }

    dimension: last_escalated_to_group {
      group_item_label: "Escalated to Group"
      group_label: "Escalations from this ticket"
      type: string
      sql: ${TABLE}.last_escalated_to_group ;;
      description: "The group that this ticket was most recently escalated to. If there was a deescalation, this could be an L1 group"
    }

    dimension: last_escalated_to_level {
      group_item_label: "Escalated to Level"
      group_label: "Escalations from this ticket"
      type: string
      sql: ${TABLE}.last_escalated_to_level ;;
      description: "The level that this ticket was most recently escalated to. If there was a deescalation, this could be L1"
    }

    dimension: escalated_from_group {
      group_item_label: "Escalated from Group"
      group_label: "Escalations to this ticket"
      type: string
      sql: ${TABLE}.escalated_from_group ;;
      description: "The group that this ticket was escalated from."
    }

    dimension: escalated_from_level {
      group_item_label: "Escalated from Level"
      group_label: "Escalations to this ticket"
      type: string
      sql: ${TABLE}.escalated_from_level ;;
      description: "The level that this ticket was escalated from"
    }

    dimension: is_this_an_escalated_ticket_from_l1 {
      group_item_label: "Escalated from L1?"
      group_label: "Escalations to this ticket"
      type: yesno
      sql: ${TABLE}.is_this_an_escalated_ticket_from_l1 ;;
      description: "Boolean to indicate if the ticket where this was escalated from was L1."
    }

    dimension: is_this_an_escalated_ticket {
      group_item_label: "Is an Escalated Ticket?"
      group_label: "Escalations to this ticket"
      type: yesno
      sql: ${TABLE}.is_this_an_escalated_ticket ;;
      description: "Boolean to indicate if the ticket where this was escalated from was L1."
    }

    dimension: incorrect_escalations_from_this_ticket {
      group_item_label: "Incorrect Escalations"
      group_label: "Escalations from this ticket"
      type: number
      sql: ${TABLE}.incorrect_escalations_from_this_ticket ;;
      description: "Number of incorrect escalations from this ticket"
    }

    dimension: incorrect_zd_escalations_from_this_ticket {
      group_item_label: "Incorrect Zendesk Escalations"
      group_label: "Escalations from this ticket"
      type: number
      sql: ${TABLE}.incorrect_zd_escalations_from_this_ticket ;;
      description: "Number of incorrect Zendesk escalations from this ticket"
    }

    dimension: incorrect_jira_escalations_from_this_ticket {
      group_item_label: "Incorrect Jira Escalations"
      group_label: "Escalations from this ticket"
      type: number
      sql: ${TABLE}.incorrect_jira_escalations_from_this_ticket ;;
      description: "Number of incorrect Jira escalations from this ticket"
    }

    dimension: escalation_macro_type {
    group_item_label: "Escalation Macro Type"
    group_label: "Escalations from this ticket"
    type: string
    sql: ${TABLE}.escalation_macro_type ;;
    description: "Categorizes the type of escalation macros used in Zendesk tickets.
    Represents predefined escalation flows triggered during support interactions."
    }

    dimension: fintech_escalation_type {
      group_item_label: "FinTech Escalation Type"
      group_label: "Escalations from this ticket"
      type: string
      sql: ${TABLE}.fintech_escalation_type ;;
      description: "Classifies escalations related to fintech issues in Zendesk tickets.
      This field helps differentiate specific types of fintech-related escalations."
    }

  dimension: success_scale_pooled_request_type {
    group_item_label: "Scale Pooled Request Type"
    group_label: "Success"
    type: string
    sql: ${TABLE}.success_scale_pooled_request_type ;;
    description: "Classifies Request Types only related to Success Scale Pooled tickets."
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

    dimension: reply_time_metric_instances {
      group_label: "SLAs - RT"
      hidden: yes
      type: number
      sql: ${TABLE}.reply_time_metric_instances ;;
      description: "Number of times a reply time metric was triggered. This combines next reply time and first reply time."
    }

    dimension: next_reply_time_metric_instances {
      group_item_label: "Metric Instances"
      group_label: "SLAs - NRT"
      type: number
      sql: ${TABLE}.next_reply_time_metric_instances ;;
      description: "Number of times a next reply time metric was triggered."
    }

    dimension: periodic_update_time_metric_instances {
      group_item_label: "Metric Instances"
      group_label: "SLAs - Periodic Update"
      type: number
      sql: ${TABLE}.periodic_update_time_metric_instances ;;
      description: "Number of times a periodic update time metric was triggered."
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
      group_item_label: "Business Seconds"
      type: number
      sql: ${TABLE}.requester_wait_time_business_seconds ;;
      description: "Total time spent working on a ticket, excluding weekends. Time from ticket created until finally solved. Excluding time spent in solved and pending. If ticket is not in solved/closed then this is null."
    }

    dimension: requester_wait_time_calendar_seconds {
      group_label: "SLAs - TPT (excluding pending and solved)"
      group_item_label: "Calendar Seconds"
      type: number
      sql: ${TABLE}.requester_wait_time_calendar_seconds ;;
      description: "Total time spent working on a ticket. Time from ticket created until finally solved. Excluding time spent in solved and pending. If ticket is not in solved/closed then this is null."
    }

    dimension: agent_work_time_business_seconds {
      group_label: "SLAs - Actionable Time (Open/New)"
      group_item_label: "Business Seconds"
      type: number
      sql: ${TABLE}.agent_work_time_business_seconds ;;
      description: "Total time spent working on a ticket, excluding weekends. Time from ticket created until finally solved. Excluding time spent in solved, hold and pending. If ticket is not in solved/closed then this is null."
    }

    dimension: agent_work_time_calendar_seconds {
      group_label: "SLAs - Actionable Time (Open/New)"
      group_item_label: "Calendar Seconds"
      type: number
      sql: ${TABLE}.agent_work_time_calendar_seconds ;;
      description: "Total time spent working on a ticket. Time from ticket created until finally solved. Excluding time spent in solved, hold and pending. If ticket is not in solved/closed then this is null."
    }

    dimension: total_periodic_update_time_business_seconds {
      hidden: yes
      group_label: "SLAs - Periodic Update"
      group_item_label: "Total Business Seconds per Ticket"
      type: number
      sql: ${TABLE}.total_periodic_update_time_business_seconds ;;
      description: "Total Minutes spent in SLA Response, excluding weekends."
    }

    dimension: total_periodic_update_time_calendar_seconds {
      hidden: yes
      group_label: "SLAs - Periodic Update"
      group_item_label: "Total Calendar Seconds per Ticket"
      type: number
      sql: ${TABLE}.total_periodic_update_time_calendar_seconds ;;
      description: "Total Minutes spent in SLA Response."
    }

    dimension: resolution_time_business_seconds {
      group_item_label: "Business Seconds"
      group_label: "SLAs - TRT"
      type: number
      sql: ${TABLE}.resolution_time_business_seconds ;;
      description: "Total time to solve a ticket, excluding weekends. Time from ticket created until the last time it was moved to solved. Excluding time spend in solved ticket status. If ticket is not in solved/closed then this is null."
    }

    dimension: resolution_time_calendar_seconds {
      group_item_label: "Calendar Seconds"
      group_label: "SLAs - TRT"
      type: number
      sql: ${TABLE}.resolution_time_calendar_seconds ;;
      description: "Total time to solve a ticket. Time from ticket created until the last time it was moved to solved. Excluding time spend in solved ticket status. If ticket is not in solved/closed then this is null."
    }

    dimension: first_reply_time_business_seconds {
      group_label: "SLAs - FRT"
      group_item_label: "Business Seconds"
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

    dimension: total_next_reply_time_business_seconds {
      hidden: yes
      group_item_label: "Total Business Seconds per Ticket"
      label: "Total NRT Business Seconds per Ticket"
      group_label: "SLAs - NRT"
      type: number
      sql: ${TABLE}.total_next_reply_time_business_seconds ;;
      description: "Total next reply time across the ticket, excluding weekends. NRT is defined as time between oldest unanswered customer comment and the next public comment from an agent."
    }

    dimension: total_next_reply_time_calendar_seconds {
      hidden: yes
      group_item_label: "Total Calendar Seconds per Ticket"
      label: "Total NRT Calendar Seconds per Ticket"
      group_label: "SLAs - NRT"
      type: number
      sql: ${TABLE}.total_next_reply_time_calendar_seconds ;;
      description: "Total next reply time across the ticket, in calendar minutes. NRT is defined as time between oldest unanswered customer comment and the next public comment from an agent."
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

    dimension: total_reply_time_business_seconds {
      hidden: yes
      group_label: "SLAs - FRT"
      group_item_label: "Business Seconds"
      type: number
      sql: ${TABLE}.total_reply_time_business_seconds ;;
      description: "Total number of business seconds used to fulfill any reply time instances on the ticket, combines first reply time and next reply time.
        Excludes weekends"
    }

    dimension: total_reply_time_calendar_seconds {
      hidden: yes
      group_label: "SLAs - RT"
      group_item_label: "Calendar Seconds"
      type: number
      sql: ${TABLE}.total_reply_time_calendar_seconds ;;
      description: "Total number of calendar seconds used to fulfill any reply time instances on the ticket, combines first reply time and next reply time.
        Includes weekends"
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

    dimension: what_is_the_issue_about_techops {
      label: "What is the Issue About?"
      group_label: "TechOps"
      type: string
      sql: ${TABLE}.what_is_the_issue_about_techops ;;
      description: "Indicates the primary reason for a TechOps-related Zendesk support ticket submitted through the TechOps form. This field captures the specific issue reported by the user, which may relate to system errors, data synchronization problems, login difficulties, or feature clarity.

        Possible values:
        - **other_techops** – A general TechOps issue that does not fit into the predefined categories.
        - **an_error_that_was_too_difficult_for_the_client_to_understand** – A complex error that the client was unable to interpret.
        - **a_worker_that_was_unable_to_login__only_for_sso_** – An issue where a worker was unable to log in due to Single Sign-On (SSO) authentication.
        - **employee_profile_data_sync** – A problem related to syncing employee profile data.
        - **feature_lacks_how_to_use_clarity** – A feature that lacks sufficient clarity on how to use it.
        - **employee_timeoff_sync** – An issue with syncing employee time-off data.
        - **invoice_not_syncing** – A problem where an invoice fails to sync properly. "
    }

  dimension: explain_the_core_issue_reported_techops {
    label: "One liner about the core issue reported"
    group_label: "TechOps"
    type: string
    sql: ${TABLE}.explain_the_core_issue_reported_techops ;;
    description: "Field to provide an explanation about the techops issue reported to give more context to the ticket "
  }


    dimension: od_article_efficiency {
      label: "OD Article Efficiency"
      group_label: "CX DTS"
      type: string
      sql: ${TABLE}.od_article_efficiency ;;
      description: "This field is used for **OKR Tracking** to ensure that **> 80% of KB Articles** are linked to Zendesk tickets.
        Possible Values
        - `od_article_information_complete`
        - `od_article_information_incomplete/outdated`
        - `od_article_information_not_found_in_opendeel`
        - `od_article_l2_process___escalation_required`  "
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

    dimension: submitter_email {
      group_label: "Submitter"
      label: "Submitter Email"
      type: string
      sql: ${TABLE}.submitter_email ;;
      description: "The email of the user who submitted the ticket. The submitter always becomes the author of the first comment on the ticket"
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
      timeframes: [
        week
      ]
      sql: ${TABLE}.internal_help_requester_cohort ;;
      description: "Cohort for the agent requesting internal help"
    }

    dimension_group: internal_help_requester_cohort_starting_flag {
      group_label: "Internal Help"
      type: time
      timeframes: [
        week
      ]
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

  dimension: entry_point {
    group_label: "Channel"
    type: string
    sql: ${TABLE}.entry_point ;;
    description: "The method by which the ticket was created in Zendesk, indicating the source or channel used to submit the ticket (e.g., internal_support_form, instant_call, scheduled_call, messaging_whatsapp, twitter_directly, login_support_form, etc.)"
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

    dimension: first_group_category_ever {
      group_label: "Group History"
      type: string
      sql: ${TABLE}.first_group_category_ever ;;
      description: "First Group Category ever assigned to ticket"
    }

    dimension: first_group_subcategory_ever {
      group_label: "Group History"
      type: string
      sql: ${TABLE}.first_group_subcategory_ever ;;
      description: "First Group SubCategory ever assigned to ticket"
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
      group_label: "[Legacy] Escalations from this ticket"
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

   #dimension: inbound_or_outbound {
   #  group_label: "» Tickets"
   #  type: string
   #  sql: ${TABLE}.inbound_or_outbound;;
   #  description: "Indicates whether the ticket is inbound or outbound based on the role of the ticket submitter and the recipient email.

   #  - If the submitter's role is either 'agent' or 'admin', the ticket is considered outbound if the recipient email is not null; otherwise, it is considered inbound.
   #  - The logic evaluates as follows:
   #  - `is_submitter_agent`: True if the submitter's role is 'agent'.
   #  - `is_submitter_admin`: True if the submitter's role is 'admin'.
   #  - `inbound_or_outbound`: 'outbound' if the submitter is either an agent or admin and the recipient email is not null; otherwise, 'inbound'."
   #}

    dimension: outbound_inbound {
      group_label: "» Tickets"
      type: string
      sql: ${TABLE}.outbound_inbound;;
      description: "Field sourced directly from the ZD ticket and maintained by Apps & Automation Team"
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

    dimension: long_process_sla_business_days {
      label: "Long Process SLA in Business Days"
      group_label: "Long Process"
      type: string
      sql: ${TABLE}.long_process_sla_business_days;;
      description: "Indicates the SLA assigned to the long process ticket in Business Days."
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

    dimension: is_ae_leading_the_convo {
      label: "Is AE leading the Convo?"
      group_label: "Success"
      type: yesno
      sql: ${TABLE}.is_ae_leading_the_convo;;
      description: "Indicates whether the Account Executive (AE) is already leading the conversation on a ticket that sits in the Scale Pooled group.

                    This field comes from a checkbox in Zendesk called **“AE leading convo”**, added by the CXAA team for the Scale CSM team. Its purpose is to provide cleaner data for reporting by marking tickets where AEs are already engaged, so these tickets can be excluded from SLA and performance metrics.

                    **Key points:**
                    - Checking this box **does not stop SLA clocks**.
                    - Tickets **cannot be rerouted** from Zendesk to Gainsight.
                    - Primarily used for **accurate reporting and performance reviews**.
                    - Ultimate solution is AE enablement; this checkbox is a temporary measure to reduce noise in reporting."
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
      sql: ${TABLE}.number_of_internal_comments;;
      description: "The total number of internal comments in the ticket, including those made by agents, requesters, and submitters."
    }

    dimension: number_of_agent_internal_comments {
      group_label: "Comments - Internal"
      label: "Agent - # Internal Comments"
      type: number
      sql: ${TABLE}.number_of_agent_internal_comments;;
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

  dimension: number_of_attachments {
    group_label: "Attachments"
    label: "All UserTypes - # Attachments"
    type: number
    sql: ${TABLE}.number_of_attachments;;
    description: "The total number of attachments in the ticket, including those made by agents, requesters, and submitters."
  }

  dimension: number_of_agent_attachments {
    group_label: "Attachments"
    label: "Agent - # Attachments"
    type: number
    sql: ${TABLE}.number_of_agent_attachments;;
    description: "The total number of attachments left on the ticket by an agent."
  }

  dimension: number_of_requester_attachments {
    group_label: "Attachments"
    label: "Requester - # Attachments"
    type: number
    sql: ${TABLE}.number_of_requester_attachments;;
    description: "The total number of attachments left on the ticket by the requester."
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

    dimension: agent_internal_comments_list {
      group_label: "Comments - Internal"
      label: "Agent - Internal Comments Aggregated"
      type: string
      sql: ${TABLE}.agent_internal_comments_list;;
      description: "List of all Internal comments left on the ticket by agents. This dimension provides a comprehensive view of interactions and should be only used with a 'contains' filter to search for specific comments within the comments list."
    }

    dimension: agent_public_comments_list {
      group_label: "Comments - Public"
      label: "Agent - Public Comments Aggregated"
      type: string
      sql: ${TABLE}.agent_public_comments_list;;
      description: "List of all Public comments left on the ticket by agents. This dimension provides a comprehensive view of interactions and should be only used with a 'contains' filter to search for specific comments within the comments list."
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

    # dimension: times_l2_escalated {
    #   group_label: "Escalations"
    #   type: number
    #   sql: ${TABLE}.times_l2_escalated ;;
    #   description: "Counts how many times a Ticket was escalated to Payroll or HRX."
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

    # dimension: is_long_hold_exit {
    #   group_label: "CX Dimensions"
    #   label: "Has Long_Hold_ Exit Tag"
    #   type: yesno
    #   sql: ${TABLE}.is_long_hold_exit = true ;;
    #   description: "Tickets that have Long Hold Exit Tag. True if tickets have the following tags: 'long_hold_exit"
    # }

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

    dimension: duration_ft_pending_fintech_support {
      label: "Fintech - Total Pending Fintech Support"
      group_item_label: "Seconds - Total"
      group_label: "Actioned Time"
      hidden: yes
      type: number
      sql:${TABLE}.duration_ft_pending_fintech_support;;
      description: "Total number of seconds the checkbox for pending fintech support was activated"
    }

    dimension: duration_ft_pending_internal_escalations {
      label: "Fintech - Total Pending Internal Escalations"
      group_item_label: "Seconds - Total"
      group_label: "Actioned Time"
      hidden: yes
      type: number
      sql:${TABLE}.duration_ft_pending_internal_escalations;;
      description: "Total number of seconds the checkbox for pending internal escalations was activated"
    }

    dimension: duration_ft_pending_psp {
      label: "Fintech - Total Pending PSP"
      group_item_label: "Seconds - Total"
      group_label: "Actioned Time"
      hidden: yes
      type: number
      sql:${TABLE}.duration_ft_pending_psp;;
      description: "Total number of seconds the checkbox for pending PSP was activated"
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

    # dimension: has_tag_reviews_no_response_from_user {
    #   group_label: "CX Dimensions"
    #   type: yesno
    #   sql: ${TABLE}.has_tag_reviews_no_response_from_user = true ;;
    #   description: "True if tickets has tag reviews_no_response_from_user."
    # }

    # dimension: has_tag_dsat_no_involvement {
    #   group_label: "DSAT"
    #   type: yesno
    #   sql: ${TABLE}.has_tag_dsat_no_involvement = true ;;
    #   description: "True if tickets has tag dsat_no_involvement."
    # }

    # dimension: has_tag_admin_reduced_trust {
    #   group_label: "CX Dimensions"
    #   type: yesno
    #   sql: ${TABLE}.tags_admin_reduced_trust = true ;;
    #   description: "True if tickets has tag admin_reduced_trust."
    # }

    dimension: has_tag_dsat_remediation {
      group_label: "DSAT"
      type: yesno
      sql: ${TABLE}.has_tag_dsat_remediation = true ;;
      description: "True if tickets has tag dsat_remediation."
    }

    # dimension: has_tag_country_l2_escalated {
    #   group_label: "Tags"
    #   type: yesno
    #   sql: ${TABLE}.has_tag_country_l2_escalated = true ;;
    #   description: "True if tickets has a tag {country}_l2_support. L2 Country POD Tickets get assigned this ticket depending on the Country Origin"
    # }

    #dimension: has_tag_l1_escalated_to_l2_support {
    #  label: "Is Escalated to L2 Support?"
    #  group_label: "CX Dimensions"
    #  type: yesno
    #  sql: ${TABLE}.has_tag_l1_escalated_to_l2_support = true ;;
    #  description: "True if any L1 tickets has the l2 Escalation tag (escalated_to_l2_support)."
    #}

    # dimension: has_tags_to_exclude_for_cx {
    #   group_label: "CX Dimensions"
    #   type: yesno
    #   sql: ${TABLE}.tags_to_exclude_for_cx = true ;;
    #   description: "True if tickets has a tag requested to be excluded by CX."
    # }

    dimension_group: first_escalated {
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
      ]
      sql: ${TABLE}.first_escalated_at ;;
      description: "Timestamp for First Escalation"
    }

    # dimension_group: proactive_call_incident_at {
    #   group_label: "CX Dimensions"
    #   type: time
    #   datatype: timestamp
    #   timeframes: [
    #     raw,
    #     time,
    #     date,
    #     week,
    #     month
    #   ]
    #   sql: ${TABLE}.proactive_call_incident_at ;;
    #   description: "Timestamp for Proactive call incident tags (call_suggested_7days,call_suggested_ai_sentiment,call_suggested_onboarding,call_suggested_multiple_reopens,call_suggested_multiple_reassignments,call_suggested_callme)"
    # }

    # dimension_group: tag_dsat_no_involvement_at {
    #   label: "Tagged DSAT No Involvement At"
    #   group_label: "DSAT"
    #   type: time
    #   datatype: timestamp
    #   timeframes: [
    #     raw,
    #     time,
    #     minute30,
    #     date,
    #     week,
    #     month,
    #     quarter,
    #     year,
    #     hour_of_day,
    #     day_of_week,
    #     day_of_month,
    #     month_name
    #   ]
    #   sql: ${TABLE}.tag_dsat_no_involvement_at ;;
    #   description: "Timestamp for Tag dsat_no_involvement"
    # }

    # dimension_group: tag_dsat_remediation_at {
    #   label: "Tagged DSAT Remediation At"
    #   group_label: "DSAT"
    #   type: time
    #   datatype: timestamp
    #   timeframes: [
    #     raw,
    #     time,
    #     minute30,
    #     date,
    #     week,
    #     month,
    #     quarter,
    #     year,
    #     hour_of_day,
    #     day_of_week,
    #     day_of_month,
    #     month_name
    #   ]
    #   sql: ${TABLE}.tag_dsat_remediation_at ;;
    #   description: "Timestamp for Tag dsat_remediation"
    # }

    # dimension_group: tag_l1_incorrect_level_raise_at {
    #   label: "L1 Incorrect Level Raise Tagged At"
    #   group_label: "Tags"
    #   type: time
    #   datatype: timestamp
    #   timeframes: [
    #     raw,
    #     time,
    #     minute30,
    #     date,
    #     week,
    #     month,
    #     quarter,
    #     year,
    #     hour_of_day,
    #     day_of_week,
    #     day_of_month,
    #     month_name
    #   ]
    #   sql: ${TABLE}.tag_l1_incorrect_level_raise_at ;;
    #   description: "Timestamp tag for 'deescalate_to_support'or 'l1_incorrect_level_raise' "
    # }

    # dimension_group: tag_escalated_to_phone_support_at {
    #   label: "L1 Tagged escalated_to_phone_support At"
    #   group_label: "Tags"
    #   type: time
    #   datatype: timestamp
    #   timeframes: [
    #     raw,
    #     time,
    #     minute30,
    #     date,
    #     week,
    #     month,
    #     quarter,
    #     year,
    #     hour_of_day,
    #     day_of_week,
    #     day_of_month,
    #     month_name
    #   ]
    #   sql: ${TABLE}.tag_escalated_to_phone_support_at ;;
    #   description: "Timestamp for tag escalated_to_phone_support "
    # }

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
        month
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

    # dimension: was_first_assigned_to_platform_and_internally_escalated {
    #   group_label: "CX Dimensions"
    #   type: yesno
    #   sql: ${TABLE}.was_first_assigned_to_platform_and_internally_escalated ;;
    #   description: "True if ticket was 1st assigned to platform pod (tag 'platform_project') and was internally escalated to L2 (tags: 'assigned_to_isaac', 'assigned_to_layla')"
    # }

    # dimension: platform_internally_escalated_to {
    #   group_label: "CX Dimensions"
    #   type: string
    #   sql: ${TABLE}.platform_internally_escalated_to ;;
    #   description: "Destination Team where the platform L1 ticket (tag 'platform_project') was internally escalated to (tags: 'assigned_to_isaac', 'assigned_to_layla')"
    # }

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

    dimension: is_org_tagged_paygroup_in_admin {
      label: "Is Org tagged 'Paygroup'?"
      group_label: "Admin Tags"
      type: yesno
      sql: ${TABLE}.is_org_tagged_paygroup_in_admin ;;
      description: "Indicates whether the organization linked to the ticket is tagged as Paygroup in admin."
    }

    dimension: is_org_tagged_ab_test_control_group_in_admin {
      label: "Is Org tagged 'AB Test Control Group'?"
      group_label: "Admin Tags"
      type: yesno
      sql: ${TABLE}.is_org_tagged_ab_test_control_group_in_admin ;;
      description: "Indicates whether the organization linked to the ticket is tagged as part of the AB test control group in admin."
    }

    dimension: is_org_tagged_ab_test_experimental_group_in_admin {
      label: "Is Org tagged 'AB Test Experimental Group'?"
      group_label: "Admin Tags"
      type: yesno
      sql: ${TABLE}.is_org_tagged_ab_test_experimental_group_in_admin ;;
      description: "Indicates whether the organization linked to the ticket is tagged as part of the AB test experimental group in admin."
    }

    dimension_group: org_tagged_ab_test_control_group_in_admin_at {
      label: "Org tagged 'AB Test Control Group' At"
      group_label: "Admin Tags"
      type: time
      timeframes: [time, date, week, month, raw]
      sql: ${TABLE}.org_tagged_ab_test_control_group_in_admin_at ;;
      description: "The timestamp when the organization linked to the ticket was tagged as part of the AB test control group in admin."
    }

    dimension_group: org_tagged_ab_test_experimental_group_in_admin_at {
      label: "Org tagged 'AB Test Experimental Group' At"
      group_label: "Admin Tags"
      type: time
      timeframes: [time, date, week, month, raw]
      sql: ${TABLE}.org_tagged_ab_test_experimental_group_in_admin_at ;;
      description: "The timestamp when the organization linked to the ticket was tagged as part of the AB test experimental group in admin."
    }

    dimension: tags {
      group_label: "Tags"
      type: string
      sql: ${TABLE}.all_tags_aggregated ;;
      description: "All tickets tags aggregated"
    }


    # dimension: was_platform_tagged {
    #   group_label: "Tags"
    #   label: "Is Platform Tagged?"
    #   type: yesno
    #   sql: ${TABLE}.tag_platform_project_at is not null ;;
    #   description: "True if ticket has platform tag: ''platform_project'"
    # }

    ##############################################################
    #          DIMENSIONS FOR CX NORAH      #
    ##############################################################

    # dimension: is_escalated_by_cx {
    #   group_label: "Escalations"
    #   type: yesno
    #   sql: ${first_escalated_date} is not null ;;
    #   description: "Tickets Escalated by CX to any L2 team. These tags are considered as a CX escalation: 'escalate_to_kyc', 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', 'escalate_to_sales', 'escalate_to_csm', 'sent_to_csm', 'escalated_to_payroll', 'jira_escalated', 'jira_update', 'jira_assignee_updated', 'jira_created', 'jira_solved', 'jira_in_progress', 'pop_request_dlocal', 'escalated_to_mobility', 'l2_slack_consult', 'l1_escalated_to_XXX', 'l2_escalated_to_XXX'"
    # }

    dimension: is_cx_escalated_to_fincrime {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_fincrime = true ;;
      description: "Tickets Escalated by CX to Fincrime. These tags are considered as a CX Escalation to FinCrime: 'escalate_to_kyc'"
    }

    dimension: is_cx_escalated_to_fintech {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_fintech = true ;;
      description: "Tickets Escalated by CX to Fintech. These tags are considered as a CX Escalation to FinCrime: 'escalated_to_fintech'"
    }

    dimension: is_cx_escalated_to_ex {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_ex = true ;;
      description: "Tickets Escalated by CX to Employee Experience. These tags are considered as a CX Escalation to EX/HRX: 'escalate_to_emp_exp', 'sent_to_exp', 'escalated_to_employee_exp', 'escalate_to_employee_experience_l1', l2_escalated_to_hrx'"
    }

    dimension: is_cx_escalated_to_sales {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_sales = true ;;
      description: "Tickets Escalated by CX to Sales. These tags are considered as a CX Escalation to Sales: 'escalate_to_sales'"
    }

    dimension: is_cx_escalated_to_csm {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_csm = true ;;
      description: "Tickets Escalated by CX to CSM. These tags are considered as a CX Escalation to CSM: 'escalate_to_csm', 'sent_to_csm'"
    }

    dimension: is_cx_escalated_to_payroll {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_payroll = true ;;
      description: "Tickets Escalated by CX to Payroll Managers. These tags are considered as a CX Escalation to Payroll: 'escalated_to_payroll', 'l2_escalated_to_payroll'"
    }

    dimension: is_cx_escalated_to_techops {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_techops = true ;;
      description: "Tickets Escalated by CX to TechOps . These tags are considered as a CX Escalation to Techops: 'escalated_to_techops'"
    }

    dimension: is_cx_escalated_to_mobility {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.is_cx_escalated_to_mobility = true ;;
      description: "Tickets Escalated by CX to Mobility. These tags are considered as a CX Escalation to mobility: 'escalated_to_mobility', 'l2_escalated_to_mobility'"
    }

    dimension: is_cx_escalated_to_slack {
      hidden: yes
      group_label: "Escalations"
      type: yesno
      sql: ${TABLE}.has_tag_l2_slack_consult ;;
      description: "Tickets Escalated by CX to Slack Consult (HRX/PRM). Tickets that have these tags combination are considered as a CX Escalation to Slack(HRX/PRM): they have the tag 'l2_slack_consult' but do not have any of these: 'l2_escalated_to_payroll', 'l2_escalated_to_mobility', l2_escalated_to_hrx'"
    }

    dimension: is_norah {
      group_label: "CX Dimensions"
      type: yesno
      sql: ${TABLE}.is_norah = true and ${TABLE}.is_client_pod is null;;
      description: "Tickets Fwd to Norah Help Desk in ZD. These tags are considered as a Norah ticket: 'norah' and doesnt have 'client_pod_1', 'client_pod_2', 'client_pod_3', 'client_pod_4'"
    }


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

    dimension: country {
      label: "Requester Country"
      group_label: "Country"
      type: string
      sql: ${TABLE}.requester_country ;;
      description: "Country Defined in Ticket"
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
      timeframes: [
        raw,
        week
      ]
      sql: ${TABLE}.escalator_cohort ;;
      description: "Escalators' Onboarding CX Cohort"
    }

    dimension_group: escalator_cohort_starting_flag {
      group_label: "Escalator"
      type: time
      timeframes: [
        raw,
        week
      ]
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

    # dimension: proactive_call_assignee_name {
    #   group_label: "CX Dimensions"
    #   type: string
    #   sql: ${TABLE}.first_proactive_call_assignee_name ;;
    #   description: "The assignee at the time that the proactive call tag was added"
    # }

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

    # dimension: has_proactive_call_incident {
    #   group_label: "CX Dimensions"
    #   type: yesno
    #   sql: ${TABLE}.has_proactive_call_incident = true;;
    #   description: "True if tickets have the following tags: call_suggested_7days, call_suggested_ai_sentiment, call_suggested_onboarding, call_suggested_multiple_reopens, call_suggested_multiple_reassignments, call_suggested_callme"
    # }

    # dimension: has_tags_user_non_responsive {
    #   group_label: "CX Dimensions"
    #   type: yesno
    #   sql: ${TABLE}.tags_non_responsive = true;;
    #   description: "True if tickets have the following tags: 'other__user_is_non-responsive_from_the_initial_message'"
    # }

    dimension: has_tags_escalated_from_support {
      group_label: "Tags"
      type: yesno
      sql: ${TABLE}.tags_escalated_from_support = true;;
      description: "True if tickets have the following tags: escalated_from_support."
    }

    dimension: has_tags_deescalated_to_support {
      group_label: "Tags"
      type: yesno
      sql: ${TABLE}.tags_deescalate_to_support = true;;
      description: "True if tickets have the following tags: deescalate_to_support."
    }

    # dimension: has_tags_l2_misescalated {
    #   group_label: "Escalations"
    #   type: yesno
    #   sql: ${TABLE}.tags_l2_misescalated = true;;
    #   description: "True if tickets have the following tags: 'l2_misescalated', 'l2_marked_incorrect_level_raise'"
    # }

    # dimension: has_tags_l2_confirmed{
    #   group_label: "Escalations"
    #   type: yesno
    #   sql: ${TABLE}.tags_l2_confirmed = true;;
    #   description: "True if tickets have the following tags: l2_confirmed."
    # }

    # dimension: has_tags_2fa_call_back{
    #   label: "Is Tagged with 2FA Call Back?"
    #   group_label: "Tags"
    #   type: yesno
    #   sql: ${TABLE}.tags_2fa_call_back = true;;
    #   description: "True if tickets have the following tags: 2fa-call-back."
    # }

    # dimension: has_tags_enterprise{
    #   label: "Is Tagged enterprise?"
    #   group_label: "Tags"
    #   type: yesno
    #   sql: ${TABLE}.tags_enterprise = true;;
    #   description: "True if tickets have the following tags: enterprise."
    # }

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
      group_label: "Escalations to this ticket"
      type: string
      sql: ${TABLE}.incorrect_level_raise_reason;;
      description: "Custom Categories created for Tickets that have any of the following Incorrect Level Raise tags:
      'deescalate_to_support_incorrect_country', 'l1_incorrect_level_raise_incorrect_country' => 'Country'
      'deescalate_to_support_incorrect_missing_info', 'l1_incorrect_level_raise_incorrect_missing_info' => 'Missing Info'
      'deescalate_to_support_incorrect_l2', 'l1_incorrect_level_raise_incorrect_l2' => 'Incorrect L2'
      'deescalate_to_support_info_available', 'l1_incorrect_level_raise_info_available' =>'Info Available'"
    }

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

    # dimension: has_tag_l2_slack_consult {
    #   group_label: "Tags"
    #   label: "Has l2_slack_consult Tag?"
    #   type: yesno
    #   sql: ${TABLE}.has_tag_l2_slack_consult ;;
    #   description: "Is true if ticket has the l2_slack_consult tag."
    # }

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

    dimension: tags_inhouse_support_chat {
      group_label: "Tags"
      label: "Has Inhouse Support Chat Tag?"
      type: yesno
      sql: ${TABLE}.tags_inhouse_support_chat ;;
      description: "Indicates whether the ticket is tagged('inhouse_support_chat') and indicates iis coming from Deel Inbox
      . Business Owner: Albert Luque"
    }

    dimension: tags_is_tagged_copilot_loaded {
      group_label: "Tags"
      label: "Has Copilot Loaded Tag?"
      type: yesno
      sql: ${TABLE}.tags_is_tagged_copilot_loaded ;;
      description: "These are tickets where the copilot app loads on an open ticket, and the agent clicks save'
      . Business Owner: Albert Luque"
    }

    dimension: tags_copilot_suggestion_inserted {
      group_label: "Tags"
      label: "Has Copilot Suggestion Inserted Tag?"
      type: yesno
      sql: ${TABLE}.tags_copilot_suggestion_inserted ;;
      description: "These are tickets that  had at least 1 agent clicking “Insert suggested answer” from Copilot'
    . Business Owner: Albert Luque"
    }

    # dimension: has_smb_pooled_scale_tag {
    #   group_label: "Tags"
    #   label: "Has smb_-_pooled_scale Tag?"
    #   type: yesno
    #   sql: ${TABLE}.has_smb_pooled_scale_tag ;;
    #   description: "Is true if ticket has these tags ('smb_-_pooled_scale')."
    # }

    # dimension: has_pooled_scale_tx_to_support_tag {
    #   group_label: "Tags"
    #   label: "Has pooled_scale_tx_to_support Tag?"
    #   type: yesno
    #   sql: ${TABLE}.has_pooled_scale_tx_to_support_tag ;;
    #   description: "Is true if ticket has these tags ('pooled_scale_tx_to_support')."
    # }

    # dimension: has_smb_tag {
    #   group_label: "Tags"
    #   label: "Has smb Tag?"
    #   type: yesno
    #   sql: ${TABLE}.has_smb_tag ;;
    #   description: "Is true if ticket has these tags ('smb')."
    # }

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

    # dimension: has_cx_transfer_to_another_pod_tag {
    #   group_label: "Tags"
    #   label: "Has CX Transfer to Another POD Tag?"
    #   type: yesno
    #   sql: ${TABLE}.has_cx_transfer_to_another_pod_tag ;;
    #   description: "Is true if ticket has any tag starting like this:('cx_transfer_to_')."
    # }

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

    dimension_group: solved {
      group_label: "Solved"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql:${TABLE}.solved_at ;;
    }

    dimension_group: first_open_at {
      group_label: "First Open"
      type: time
      datatype: timestamp
      timeframes: [
        raw,
        time,
        date,
        week,
      ]
      sql:${TABLE}.first_open_at ;;
    }


  dimension: custom_fincrime_ops_case_category {
    group_label: "FinCrime"
    label: "FinCrime Ops Case Category"
    type: string
    sql:${TABLE}.custom_fincrime_ops_case_category;;
    description: "
    Indicates the FinCrime Ops category assigned to the Zendesk ticket based on tags present in the `all_tags_aggregated` field.

    **Mapping logic:**
      - **RFI** — Tags include `withdrawals__rfi` or `pay-out__rfis`
      - **Transaction Monitoring** — Tag includes `fincrime__transaction_monitoring`
      - **KYC** — Tags include `new_kyc_request`, `manual_kyc`, `fincrime__kyc_approval`, or `fincrime__kyc_rejection`
      - **EDD** — Tags include `fincrime__edd_1_general` or `fincrime__edd_2_general` or `fincrime__cdd_1_general` or `fincrime__cdd_2_general`
      - **POA** — Tags include `fincrime_poa`, `fincrime__proof_of_location`, or `proof_of_location`
      - **Other** — Returned when none of the above tags are present

    This field helps classify tickets into operational categories for reporting and workflow routing."
  }

#}

  }
