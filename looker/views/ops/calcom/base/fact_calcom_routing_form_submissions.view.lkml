view: fact_calcom_routing_form_submissions {
  sql_table_name:
  -- if dev -- dev_analytics.ops.fact_calcom_routing_form_submissions
  -- if prod -- analytics.ops.fact_calcom_routing_form_submissions
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:23/05/25;;
## Updated date:23/05/25;;
## Description:' Cal.com mart table to track form submissions. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: form_submission_id {
    type: string
    group_label: "IDs"
    primary_key: yes
    sql: ${TABLE}.form_submission_id ;;
    description: "Unique identifier for each form submission."
  }

  dimension: routed_to_booking_uid {
    label: "Submission Booking ID"
    group_label: "IDs"
    type: string
    sql: ${TABLE}.routed_to_booking_uid ;;
    description: "The booking ID the form submission is linked to."
  }

  dimension: form_name {
    type: string
    sql: ${TABLE}.form_name ;;
    description: "The name of form submitted."
  }

  dimension_group: submitted_at {
    label: "Form Submitted"
    type: time
    timeframes: [
      time,
      date,
      week,
      day_of_week,
      day_of_month,
      month,
      quarter,
      year
    ]
    sql: cast(${TABLE}.submitted_at AS timestamp_ntz) ;;
    description: "The date and time when the form is submitted."
  }

  dimension: email_id {
    hidden: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.email_id ;;
    description: "Hashed email of the form filler."
  }

  dimension: email_date_id {
    hidden: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.email_date_id ;;
    description: "The unique identifier per email per date, used to track unique form submissions."
  }

  dimension: country {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.country ;;
    description: "Country where the user or company currently operates."
  }

  dimension: company_size {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.company_size ;;
    description: "Range bucket representing company headcount (e.g., 1-20, 21-200)."
  }

  dimension: company_name {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.company_name ;;
    description: "Legal or trading name of the business entity."
  }

  dimension: which_region_do_you_need_immigration_services_for {
    group_label: "Form Fields"
    label: "Region Immigration Services Needed"
    type: string
    sql: ${TABLE}.which_region_do_you_need_immigration_services_for ;;
    description: "Geographic region where immigration support is required (e.g., EU, APAC)."
  }

  dimension: which_country_do_you_need_a_visa_in {
    group_label: "Form Fields"
    label: "Country Visa Needed"
    type: string
    sql: ${TABLE}.which_country_do_you_need_a_visa_in ;;
    description: "Specific country for which the user seeks a visa."
  }

  dimension: what_is_the_primary_reason_for_your_inquiry {
    group_label: "Form Fields"
    label: "Primary Reason For Inquiry"
    type: string
    sql: ${TABLE}.what_is_the_primary_reason_for_your_inquiry ;;
    description: "Main objective of the form submission (e.g., hiring, relocation, compliance)."
  }

  dimension: timeline {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.timeline ;;
    description: "Desired start date or urgency of the service."
  }

  dimension: select_your_employment_situation {
    group_label: "Form Fields"
    label: "Employment Situation"
    type: string
    sql: ${TABLE}.select_your_employment_situation ;;
    description: "Current work status (employed, self-employed, student, etc.)."
  }

  dimension: role {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.role ;;
    description: "Job title or position of the person filling out the form."
  }

  dimension: products_of_interest {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.products_of_interest ;;
    description: "Specific products and/or services that interest the user."
  }

  dimension: lead_source {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.lead_source ;;
  }

  dimension: please_select_what_your_issue_is_related_to {
    group_label: "Form Fields"
    label: "Issue Related To"
    type: string
    sql: ${TABLE}.please_select_what_your_issue_is_related_to ;;
    description: "Category that best matches the user’s question or problem."
  }

  dimension: please_select_the_employment_country_the_inquiry_is_about {
    group_label: "Form Fields"
    label: "Employment Country of Inquiry"
    type: string
    sql: ${TABLE}.please_select_the_employment_country_the_inquiry_is_about ;;
    description: "Country where the employee or candidate will work."
  }

  dimension: please_give_as_much_details_as_possible {
    group_label: "Form Fields"
    label: "Details of Inquiry"
    type: string
    sql: ${TABLE}.please_give_as_much_details_as_possible ;;
    description: "Free-text box for context, requirements, or constraints."
  }

  dimension: how_urgent_is_this {
    group_label: "Form Fields"
    label: "Urgency of Inquiry"
    type: string
    sql: ${TABLE}.how_urgent_is_this ;;
    description: "User-selected priority level."
  }

  dimension: headquarters {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.headquarters ;;
    description: "Location of the company’s main office."
  }

  dimension: company_website {
    group_label: "Form Fields"
    type: string
    sql: ${TABLE}.company_website ;;
    description: "Official website URL of the company."
  }

  dimension: choose_your_account_type_on_deel {
    group_label: "Form Fields"
    label: "Account Type on Deel"
    type: string
    sql: ${TABLE}.choose_your_account_type_on_deel ;;
    description: "Selected account category inside Deel (employer, contractor, etc.)."
  }

  dimension: any_other_info_you_would_like_to_share {
    group_label: "Form Fields"
    label: "Other Info"
    type: string
    sql: ${TABLE}.any_other_info_you_would_like_to_share ;;
    description: "Optional open text for further comments or clarifications."
  }

  #}

  }
