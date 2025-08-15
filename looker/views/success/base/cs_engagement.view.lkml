view: cs_engagement {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.cs_engagement
   -- if prod -- analytics.customer_success.cs_engagement
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JULIANO_GARCIA' ;;
## Created date:09/27/24;;
## Updated date:09/27/24;;
## Description:'This view brings visibility on daily Organization activity towards the engagement level and funnel as defined by Customer Sucess team. This is the source of tructh in Looker for Disengaged Clients and Engament Curve related metrics.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model. Granular to Reporting Date & Organization ID"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: account_csm_id {
    type: string
    sql: ${TABLE}.account_csm_id ;;
    description: "The Salesforce ID of the assigned CSM owner at the date of reporting."
  }

  dimension: csm_journey {
    type: string
    sql: ${TABLE}.csm_journey ;;
    description: "CSM Journey for the organization at the reporting date."
  }

  dimension: csm_client_segment_at_date {
    type: string
    sql: ${TABLE}.csm_client_segment_at_date ;;
    description: "The CSM Segment at the reporting date. Assumes the first GS snapshot - Jan 23rd, 2024 - for dates before that."
  }

  dimension: client_engagement_status_raw {
    type: string
    hidden: yes
    sql: ${TABLE}.client_engagement_status ;;
    description: "The engagement status of the organization in the reporting date."
  }

  dimension: account_csm_email {
    type: string
    sql: ${TABLE}.account_csm_email ;;
    description: "The work email of the CSM assigned to that Account in the reporting date."
  }

  dimension: saas_primary_product_codes_m0 {
    type: string
    sql: ${TABLE}.saas_primary_product_codes_m0 ;;
    description: "List of all the primary product codes that are generating revenue for the organization in the month of the reporting date."
  }

  dimension: csm_engagement_framework_status {
    type: string
    sql: ${TABLE}.csm_engagement_framework_status ;;
    description: "Classifies the Client's engagement level into a the CSM Engagement Framework categories to be used as an evaluation of CSM's portifolio concentration."
  }

  dimension: csm_engagement_framework_status_end_last_quarter {
    type: string
    sql: ${TABLE}.csm_engagement_framework_status_end_last_quarter ;;
    description: "Defines the Organization's CSM Framework Status in the last day of the previous quarter from the reporting date. This is used as baseline for target setting."
  }

  dimension: csm_client_segment_end_last_quarter {
    type: string
    sql: ${TABLE}.csm_client_segment_end_last_quarter ;;
    description: "The CSM Segment on the last day of the previous quarter."
  }

  dimension: account_csm_job_title_end_last_quarter {
    type: string
    hidden: yes
    sql: ${TABLE}.account_csm_job_title_end_last_quarter ;;
    description: "The job title (at the end of the previous quarter) of the CSM assigned to that Account in the reporting date; If the CSM joined during the quarter, this field retrieves their job title at reporting date."
  }

  dimension: account_csm_job_title_adjusted_end_last_quarter {
    type: string
    hidden: yes
    sql: ${TABLE}.account_csm_job_title_adjusted_end_last_quarter ;;
    description: "The simplified job title (at the end of the previous quarter) of the CSM assigned to that Account in the reporting date; If the CSM joined during the quarter, this field retrieves their simplified job title at reporting date."
  }

  dimension: engagement_score_target_level {
    type: string
    sql: ${TABLE}.engagement_score_target_level ;;
    description: "The level of the target Engagement score, based on the seniority (at the end of the previous quarter) of the CSM assigned to that Account in the reporting date (team members above Senior CSM are assigned the same level as Senior CSMs); If the CSM joined during the quarter, this field retrieves the level of the target based on the CSM's seniority at reporting date."
  }

  dimension: engagement_strength {
    type: string
    sql: ${TABLE}.engagement_strength ;;
    description: "Classification of the level of engagement strength for each Organization between `Disengaged`, `Low Engagement` and `High Engagement`."
  }

  dimension: engagement_window_length {
    type: number
    sql: ${TABLE}.engagement_window_length ;;
    description: "Number of days which an Organization needs to have without any activity in Gainsight to be considered as disengaged. It's based on the assigned CSM segment and last month SaaS revenue."
  }

  dimension: engagement_cadence_window_days {
    type: number
    sql: ${TABLE}.engagement_cadence_window_days ;;
    description: "Recommended number of days between engagement activities, used as the basis for the CSM Engagement Cadence Score. It's based on the organization's revenue-based segment:
    * L1: 14 days
    * L2: 30 days
    * L3 / Scale: 90 days"
  }

  dimension: days_since_last_activity {
    type: number
    sql: ${TABLE}.days_since_last_activity ;;
    description: "Number of days between the the engagement qualifying activity recorded in Gainsight, before the reporting date."
  }

  dimension: days_since_last_meeting_activity {
    type: number
    sql: ${TABLE}.days_since_last_meeting_activity ;;
    description: "Number of days between the the engagement qualifying activity recorded in Gainsight that is type meeting, before the reporting date."
  }

  dimension: days_since_last_non_email_activity {
    type: number
    hidden: yes
    sql: ${TABLE}.days_since_last_non_email_activity ;;
    description: "Number of days between the the engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date."
  }

  dimension: days_since_last_high_engagement_activity {
    type: number
    sql: ${TABLE}.days_since_last_high_engagement_activity ;;
    description: "Number of days between the last high engagement qualifying activity recorded in Gainsight and the reporting date. High engagement qualifying activity type names: 'Meeting', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit'."
  }

  dimension: days_since_last_low_engagement_activity {
    type: number
    sql: ${TABLE}.days_since_last_low_engagement_activity ;;
    description: "Number of days between the last high engagement qualifying activity recorded in Gainsight and the reporting date. Low engagement qualifying activity type names: 'Email', 'Slack/WhatsApp'."
  }

  dimension: days_since_last_exec_activity {
    type: number
    sql: ${TABLE}.days_since_last_exec_activity ;;
    description: "Number of days since the last executive activity was held."
    html:
    <a target="new" href="/looks/12977?f[gainsight_activity_timeline.organization_id]={{ organization_id._value }}&f[gainsight_activity_timeline.activity_date]={{ last_executive_engagement_activity_date._value }}" title="View Details of Activity">{{ days_since_last_exec_activity._value }}</a>
    ;;
  }

  dimension: csm_engagement_framework_score {
    type: number
    hidden: yes
    sql: ${TABLE}.csm_engagement_framework_score ;;
    description: "Classifies the Client's engagement level into a the CSM Engagement Framework scores to be used as an evaluation of CSM's portifolio concentration."
  }

  dimension: last_executive_engagement_activity_date {
    type: date
    sql: ${TABLE}.last_executive_engagement_activity_date ;;
    description: "Date of the last executive activity recorded in Gainsight."
    html:
    <a target="new" href="/looks/12977?f[gainsight_activity_timeline.organization_id]={{ organization_id._value }}&f[gainsight_activity_timeline.last_executive_engagement_activity_date]={{ reporting_date._value }}" title="View Details of Activity">{{ last_executive_engagement_activity_date._value }}</a>
    ;;
  }

  dimension: target_baseline_csm_engagement_framework_score {
    type: number
    hidden: yes
    sql: ${TABLE}.target_baseline_csm_engagement_framework_score ;;
    description: "Engagement Framework score at the baseline date, where the baseline date is the last date of the previous quarter. This baseline is used to calculate targets in Looker."
  }

  dimension: csm_engagement_cadence_score {
    type: number
    hidden: yes
    sql: ${TABLE}.csm_engagement_cadence_score ;;
    description: "Assesses the engagement cadence between the CSM and the client, based on the recommended cadence windows per revenue-based client segment (L1: 14 days, L2: 30 days, L3 / Scale: 90 days). Points (0 - 4) are attributed as follows:
    * 0 points: Client has no activity ever OR Client's last activity has more than 100% delay (2 * cadence window) and is of low-engagement type
    * 1 point: Client's last activity has more than 100% delay (2 * cadence window) and is of high-engagement type OR Client's last activity has less than 100% delay (2 * cadence window) and is of low-engagement type
    * 2 points: Client's last activity has 50% - 100% delay (1.5 * cadence window - 2 * cadence window) and is of high-engagement type
    * 3 points: Client's last activity has 0% - 50% delay (0 * cadence window - 1.5 * cadence window) and is of high-engagement type
    * 4 points: Client's last activity has no delay (<= 1 * cadence window) and is of high-engagement type"
  }

  dimension: total_golden_points {
    type: number
    sql: ${TABLE}.total_golden_points ;;
    description: "Part of CSM scoring system - sum of feature, product and integration points"
    link: {
      label: "Golden Deel Dashboard"
      url: "/dashboards/2610?Industry=&Organization+ID={{ organization_id._value }}&Organization+Name=&CSM=&Organization+Country+Code=&Total+active+contracts=%3E0&Account+CSM+Segment=&Is+Organization+Churned+%28Yes+%2F+No%29=No&CS+Manager+Name=&Account+Owner=&CSM+Journey=CSM+Owned"
    }
  }

  dimension: total_points_to_golden {
    type: number
    sql: ${TABLE}.total_points_to_golden ;;
    description: "Number of points remaining for the Organization to reach Golden status."
    link: {
      label: "Golden Deel Dashboard"
      url: "/dashboards/2610?Industry=&Organization+ID={{ organization_id._value }}&Organization+Name=&CSM=&Organization+Country+Code=&Total+active+contracts=%3E0&Account+CSM+Segment=&Is+Organization+Churned+%28Yes+%2F+No%29=No&CS+Manager+Name=&Account+Owner=&CSM+Journey=CSM+Owned"
    }
  }

  dimension: saas_revenue_growth_in_window {
    type: string
    hidden:  yes
    sql: ${TABLE}.saas_revenue_growth_in_window ;;
    description: "SaaS Revenue growth when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months."
  }

  dimension: num_saas_primary_products_added {
    type: number
    sql: ${TABLE}.num_saas_primary_products_added ;;
    description: "Number of SaaS revenue generating primary products increased when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months."
  }

  dimension: is_last_available_reporting_date {
    type: yesno
    sql: ${TABLE}.is_last_available_reporting_date ;;
    description: "Boolean that defines if the Reporting Date corresponds to the last available (to be used as a filter in Looker in order to see the latest data)."
  }

  dimension: is_week_last_day_or_now {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_week_last_day_or_now ;;
    description: "Indicates if it's the last day of the week or the current date."
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Indicates if it's the last day of the month or the current date."
  }

  dimension: is_quarter_last_day_or_now {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_quarter_last_day_or_now ;;
    description: "Indicates if it's the last day of the quarter or the current date."
  }

  dimension: is_year_last_day_or_now {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_year_last_day_or_now ;;
    description: "Indicates if it's the last day of the year or the current date."
  }

  dimension: is_first_date_reporting_quarter {
    type: yesno
    hidden: no
    sql: ${TABLE}.is_first_date_reporting_quarter ;;
    description: "Boolean that flags if the reporting date corresponds to the first date of the reporting quarter."
  }

  dimension: is_almost_disengaged {
    type: yesno
    sql: ${TABLE}.is_almost_disengaged ;;
    description: "Defines if the organization is at risk of being classified as Disengaged. Doesn't have a slack channel and is 7 days away from having a full engagement window with no activity."
  }

  dimension: is_disengaged {
    type: yesno
    sql: ${TABLE}.is_disengaged ;;
    description: "Defines if the organization is classified as Disengaged. Is active in month, doesn't have a slack channel and hadn't any activity during the engagement widow."
  }

  dimension: is_low_engagement {
    type: yesno
    sql: ${TABLE}.is_low_engagement ;;
    description: "Defines if the organization is classified as Low Engagement. Is active in month, doesn't have a slack channel and only had activities of `Email` type in Gainsight during the engagement window."
  }

  dimension: is_high_engagement {
    type: yesno
    sql: ${TABLE}.is_high_engagement ;;
    description: "Defines if the organization is classified as Low Engagement. Is active and had activities other than `Email` in Gainsight during the engagement window OR has a slack channel."
  }

  dimension: is_golden_organization {
    type: yesno
    sql: ${TABLE}.is_golden_organization ;;
    description: "Defines if organization is golden in the reporting date."
  }

  dimension: is_csm_first_assigned_in_quarter {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_csm_first_assigned_in_quarter ;;
    description: "Defines if the CSM assigned to the organization at reporting date has been first assigned to the client during the reporting quarter (i.e. the client didn't exist and/or didn't have a CSM assigned at the end of the previous quarter)."
  }

  dimension: is_csm_reassigned_in_quarter {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_csm_reassigned_in_quarter ;;
    description: "Defines if the CSM assigned to the organization at reporting date is not the same CSM that was assigned at the end of the previous quarter."
  }

  dimension: is_csm_new_joiner_in_quarter {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_csm_new_joiner_in_quarter ;;
    description: "Defines if the CSM assigned to the organization at reporting date has joined Deel during the reporting quarter (i.e. did not exist at the end of the previous quarter)."
  }

  dimension: has_slack_channel {
    type: yesno
    sql: ${TABLE}.has_slack_channel ;;
    description: "Defines if organization has a Slack channel in the reporting date."
  }

  dimension: is_escalations_only {
    type: yesno
    sql: ${TABLE}.is_escalations_only ;;
    description: "Defines if the organization's CSM journey is 'Escalations Only'."
  }

  dimension: is_csm_scaled_pooled {
    type: yesno
    sql: ${TABLE}.is_csm_scaled_pooled ;;
    description: "Defines if the CSM assigned to the organization at reporting date is 'Scaled Pooled' or 'CSM team'."
  }

  dimension: was_csm_scaled_pooled_end_last_quarter {
    type: yesno
    hidden: yes
    sql: ${TABLE}.was_csm_scaled_pooled_end_last_quarter ;;
    description: "Defines if the CSM assigned to the organization at the end of the previous quarter was 'Scaled Pooled' or 'CSM team'"
  }

  dimension: has_new_saas_primary_product_added {
    type: yesno
    sql: ${TABLE}.has_new_saas_primary_product_added ;;
    description: "Defines if organization has started using a new SaaS revenue generating primary product when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months."
  }

  dimension: has_saas_expansion {
    type: yesno
    sql: ${TABLE}.has_saas_expansion ;;
    description: "Defines if organization grew its SaaS Revenue in 25% or more when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months."
  }

  dimension: has_order_form {
    type: yesno
    sql: ${TABLE}.has_order_form ;;
    description: "Defines if organization had an active Order Form in admin in the reporting date."
  }

  dimension: has_exec_engagement {
    type: yesno
    sql: ${TABLE}.has_exec_engagement ;;
    description: "Boolean to flag if a meeting or client visit occurred from an executive. This is based on segment, if L1 -> Director+, L2 -> CSM Manager, L3 -> CSM."
  }

  dimension: is_active_in_month {
    type: yesno
    sql: ${TABLE}.is_active_in_month ;;
    description: "Defines if organization is classified as Active by CS standpoint. Has already generated SaaS revenue and is not churned or churning in the month of the reporting date."
  }

  dimension: was_active_end_last_quarter {
    type: yesno
    hidden: yes
    sql: ${TABLE}.was_active_end_last_quarter ;;
    description: "Boolean that flags if Organization was considered Active in the last day of the previous quarter from the reporting date. Organizations flagged as 'True' are also included in reporting for target comparison purposes."
  }

  dimension: is_included_in_portfolio {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_included_in_portfolio ;;
    description: "Boolean that flags whether or not the organization should be included in portfolio reports (organization must be active in the reporting month and not belong to the 'Pooled Scale' segment)."
  }

  dimension: was_included_in_portfolio_end_last_quarter {
    type: yesno
    hidden: yes
    sql: ${TABLE}.was_included_in_portfolio_end_last_quarter ;;
    description: "Boolean that flags whether or not the organization should have been included in portfolio reports at the end of the previous quarter (organization must have been active in the reporting month and not having belonged to the 'Pooled Scale' segment)."
  }

  dimension: is_included_in_report {
    type: yesno
    sql: ${TABLE}.is_included_in_report ;;
    description: "Boolean that flags whether or not the organization should be included in any reports (is_included_in_portfolio or (was_included_in_portfolio_end_last_quarter AND was_csm_scaled_pooled_end_last_quarter))."
  }

  dimension: reporting_date {
    type: date
    allow_fill: no
    hidden: no
    sql: ${TABLE}.reporting_date ;;
    description: "The date value."
  }

  dimension: first_date_reporting_quarter {
    type: date
    allow_fill: no
    hidden: no
    sql: ${TABLE}.first_date_reporting_quarter ;;
    description: "First date of the current reporting quarter."
  }

  dimension: date_end_last_quarter {
    type: date
    allow_fill: no
    hidden: no
    sql: ${TABLE}.date_end_last_quarter ;;
    description: "Last date of the previous quarter."
  }

  dimension: last_activity_date {
    type: date
    sql: ${TABLE}.last_activity_date ;;
    description: "Date of the last engagement qualifying activity recorded in Gainsight, before the reporting date. Engagement qualifying activity type names: 'Meeting', 'Email', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit', 'Slack/Whatsapp'."
  }

  dimension: last_meeting_activity_date {
    type: date
    sql: ${TABLE}.last_meeting_activity_date ;;
    description: "Date of the last engagement qualifying activity recorded in Gainsight, before the reporting date. Engagement qualifying activity type is Meeting."
  }

  dimension: last_non_email_activity_date {
    type: date
    hidden: yes
    sql: ${TABLE}.last_non_email_activity_date ;;
    description: "Date of the last engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date."
  }

  dimension: last_high_engagement_activity_date {
    type: date
    sql: ${TABLE}.last_high_engagement_activity_date ;;
    description: "Date of the last high engagement qualifying activity recorded in Gainsight, before the reporting date. High engagement qualifying activity type names: 'Meeting', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit'."
  }

  dimension: last_low_engagement_activity_date {
    type: date
    sql: ${TABLE}.last_low_engagement_activity_date ;;
    description: "Date of the last low engagement qualifying activity recorded in Gainsight, before the reporting date. Low engagement qualifying activity type names: 'Email', 'Slack/WhatsApp'."
  }

  dimension: latest_order_form_end_date {
    type: date
    sql: ${TABLE}.latest_order_form_end_date ;;
    description: "Date on which the latest Order Form of the Organization ends."
  }

#}

}
