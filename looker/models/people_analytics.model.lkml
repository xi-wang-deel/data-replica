connection: "people_analytics"

# Source schema includes
include: "../views/people_analytics/*/*.view.lkml"
include: "../views/people_analytics/*/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

access_grant: internal_comp {
  user_attribute: can_access_aggregated_internal_compensation
  allowed_values: ["yes"]
}


################
#---EXPLORES---#
################

# # Select the views that should be a part of this model,
# # and define the joins that connect them together.
#
explore: dim_deel_employees_ssot {
  view_label: "Deel Worker Data"
  label: "[DEPRECATED] Deel Worker Data"
  description: "This contains Deel Worker information for the People team. This pulls directly from Deel HR."

  join: deel_pto_requests {
    view_label: "Deel Worker PTO Requests"
    relationship: one_to_many
    type: left_outer
    sql_on: ${dim_deel_employees_ssot.work_email} = ${deel_pto_requests.deel_work_email};;
  }

  join: deel_pto_logs {
    view_label: "Daily PTO Logs"
    relationship: one_to_many
    type: left_outer
    sql_on: ${deel_pto_logs.engage_ninja_pto_request_id} = ${deel_pto_requests.deel_pto_request_id} ;;
  }

  join: dim_deel_profile {
    view_label: "PTO Requestor Profile Information"
    relationship: many_to_one
    sql_on: ${deel_pto_requests.requestor_profile_id} = ${dim_deel_profile.profile_id} ;;
  }

  join: dim_terminations {
    view_label: "Terminations"
    relationship: one_to_many
    type: left_outer
    sql_on: ${dim_deel_employees_ssot.contract_id} = ${dim_terminations.contract_id} ;;
  }

  sql_always_where: {% if dim_deel_employees_ssot.enable_manager_filter_str._parameter_value == "'Yes'" %}

  (contains(${manager_route}, '{{ _user_attributes["name"] }}') or ${preferred_name} = '{{ _user_attributes["name"] }}')
  {% else %}
  1=1
  {% endif %} ;;

}

explore: fact_employee_contracts_monthly {
  view_label: "Worker Contract Activity"
  label: "Worker Contract Activity"

  join: dim_terminations {
    view_label: "Contract Terminations"
    relationship: many_to_one
    type: left_outer
    sql_on: ${fact_employee_contracts_monthly.contract_id} = ${dim_terminations.contract_id} ;;
  }

  join: dim_deel_employees_ssot {
    view_label: "Worker Dimensions"
    relationship: many_to_one
    type: left_outer
    sql_on: ${fact_employee_contracts_monthly.contract_oid} = ${dim_deel_employees_ssot.contract_oid} ;;
  }
}

explore: fact_hris_data_quality_checks {
  label: "Data Audit SSOT x HRIS"
  view_label: "Data Audit"
  description: "This explore contains the data check across the SSOT Google Spreadsheet and Deel HRIS system."

}

explore: dim_department_lookup {
  label: "Department x Finance Look Up Table"
  view_label: "Look Up Table"
  description: ""

}

explore: fact_slack_users_analytics_weekly {
  label: "Slack Analytics Deelers"
  view_label: "Slack Weekly Activity"
  description: "This explore contains data about Deelers regarding their weekly activities on Slack"
}

explore: derived_workers_daily_activity {
  hidden: yes
}
explore: fact_workers_daily_activity {
  label: "Deelers Daily Activity"
  join: dim_deel_employees_ssot {
    view_label: "Worker Dimensions"
    relationship: many_to_one
    type: left_outer
    sql_on:
    ${fact_workers_daily_activity.deel_workers_hris_id} = ${dim_deel_employees_ssot.deel_workers_hris_id} ;;
  }
  join: derived_workers_daily_activity {
    # view_label: "Derived Daily Table"
    relationship: one_to_one
    type: left_outer
    sql_on:
    ${fact_workers_daily_activity.base_date} = ${derived_workers_daily_activity.base_date};;
    view_label: ""     # removes the section name in the picker
    fields: []         # brings in no fields visibly
  }

  sql_always_where: {% if fact_workers_daily_activity.enable_manager_filter_str._parameter_value == "'Yes'" %}

  (contains(${manager_route}, '{{ _user_attributes["name"] }}') or ${preferred_name} = '{{ _user_attributes["name"] }}')
  {% else %}
  1=1
  {% endif %} ;;

}

explore: fact_workers_monthly_activity {
  label: "Deelers Monthly Activity"

}

explore: fact_ashby_candidates {
  label: "Ashby Recruiting"
  view_label: "Candidates"
  description: "Explore containing Ashby information, regarding candidates and internal users"


  join: dim_deel_employees_ssot {
    view_label: "Worker Data"
    relationship: one_to_one
    type: left_outer
    sql_on: ${fact_ashby_candidates.candidate_email_address} = ${dim_deel_employees_ssot.personal_email} and ${dim_deel_employees_ssot.is_last_record};;
  }
}

explore: attribute_test {
  label: "Security Attribute Testing"
  sql_always_where: {% if attribute_test.enable_manager_filter_str._parameter_value == "'Yes'" %}

      (contains(${manager_route}, '{{ _user_attributes["name"] }}') or ${preferred_name} = '{{ _user_attributes["name"] }}')
    {% else %}
      1=1
    {% endif %} ;;
}

explore: dim_deel_employees_hris_cleaned {
  view_label: "Deel Worker Data"
  label: "Deel Worker Data"
  description: "This contains Deel Worker information for the People team. This pulls directly from Deel HR."

  sql_always_where: {% if dim_deel_employees_hris_cleaned.enable_manager_filter_str._parameter_value == "'Yes'" %}

  (contains(${manager_route}, '{{ _user_attributes["name"] }}') or ${preferred_name} = '{{ _user_attributes["name"] }}')
  {% else %}
  1=1
  {% endif %} ;;
  }

  explore: int_ashby_openings {
    label: "Ashby Openings"
    view_label: "Openings"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${int_ashby_openings.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id};;
    }

    join: stg_deel__hc_planning_counts {
      view_label: "HC Planning"
      relationship: many_to_one
      type: full_outer
      sql_on: ${int_ashby_openings.hc_planning_group} = ${stg_deel__hc_planning_counts.hc_planning_group} ;;
    }
  }

  explore: fact_compliance_certifications {
    label: "Learning"
    view_label: "Compliance Certification"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${fact_compliance_certifications.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }
  }

  explore: im_combined_requests {
    label: "Combined Requests"
    view_label: "Combined Requests"
    description: "Explore that combines the requests coming from the HCP and IPO sources"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${im_combined_requests.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }
  }

  explore: fact_deel_all_contracts {
    label: "All Contracts"
    view_label: "Contracts"
    description: "Explore containing all contracts and employment terms/amendments of Deelers"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${fact_deel_all_contracts.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }
  }

  explore: im_time_off {
    label: "PTO"
    view_label: "Time Off"
    description: "Explore containing information about time off of workers"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Recipient Worker Data"
      relationship: many_to_one
      sql_on: ${im_time_off.recipient_worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }
  }

  explore: dim_hris_quality_model {
    label: "Data Quality"
    view_label: "HRIS Data Quality"
    description: "Explore containing Data Quality of the HRIS data"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${dim_hris_quality_model.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }
  }

  explore: fact_prp_case_logs {
    label: "PRP"
    view_label: "PRP Case Logs"
    description: "Explore containing PRP case logs"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${fact_prp_case_logs.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }
  }

  explore: fact_deel_pmc_evaluations {
    label: "PMC"
    view_label: "PMC Evaluations"
    description: "Explore PMC Evaluations"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${fact_deel_pmc_evaluations.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }
  }

  explore: fact_deel_engagement_responses {
    label: "Engagement"
    view_label: "Engagement Data"
    description: "Explore containing data about workers engagement."

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${fact_deel_engagement_responses.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }

    join: fact_deel_pmc_evaluations {
      view_label: "PMC Data"
      relationship: many_to_one
      sql_on: ${fact_deel_engagement_responses.worker_id} = ${fact_deel_pmc_evaluations.worker_id} ;;
    }
  }

  explore: fact_workers_terminations {
    label: "Workers' Termination Data"
    view_label: "Termination Data"

    join: dim_deel_employees_hris_cleaned {
      view_label: "Workers' Data"
      relationship: many_to_one
      sql_on:
        ${fact_workers_terminations.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id}
      or ${fact_workers_terminations.work_email} = ${dim_deel_employees_hris_cleaned.work_email}
      or lower(trim(${fact_workers_terminations.team_member_full_name})) = trim(lower(${dim_deel_employees_hris_cleaned.preferred_name})) ;;
    }

  }

  explore: im_headcount {
    label: "Headcount"
    view_label: "IM Headcount"
    description: "Headcount information mart combining HRIS, ATS, and Jira request data for openings, backfills, and department resolution."

    join: dim_deel_employees_hris_cleaned {
      view_label: "Worker Data"
      relationship: many_to_one
      sql_on: ${im_headcount.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
    }
  }

explore: access_test {
  sql_always_where: 1 = 1

  {% if access_test.enable_manager_filter_str._parameter_value == "'Yes'" %}
  and contains(${manager_route_inclusive}, '{{ _user_attributes["name"] }}')
  {% endif %}

  {% if access_test.enable_hrbp_filter_str._parameter_value == "'Yes'" %}
  and ${hr_business_partner} = '{{ _user_attributes["name"] }}'
  {% endif %} ;;

}

explore: fact_daily_workers {
  label: "Workers"
  view_label: "Daily Workers"
  description: "Daily worker status information mart combining HRIS data to track active and terminated workers."

  join: dim_deel_employees_hris_cleaned {
    view_label: "Worker Data"
    relationship: many_to_one
    sql_on: ${fact_daily_workers.worker_id} = ${dim_deel_employees_hris_cleaned.worker_id} ;;
  }
}


  ### SHARED SCHEMA EXPLORES ###

explore: fact_internal_department_costs {
  required_access_grants: [internal_comp]
  label: "Internal Department Costs"
  view_label: "Internal Department Costs"
  description: "This model brings information of department costs"
}
