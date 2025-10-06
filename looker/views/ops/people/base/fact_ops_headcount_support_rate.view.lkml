view: fact_ops_headcount_support_rate {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_ops.fact_ops_headcount_support_rate
   -- if prod -- people_analytics.dbt_ops.fact_ops_headcount_support_rate
   ;;
##################
#---VIEW ADMIN---#
##################
#{
## Owner:'HANNAH_WEBB' ;;
## Created date:02/28/25;;
## Updated date:02/28/25;;
## Description:'COmpany Departments aggregated Headcount to analyze Efficiency and other KPIs';;
#}
##################
#---DIMENSIONS---#
##################
#{
    dimension: unique_key {
      primary_key: yes
      hidden: yes
      type: string
      sql: ${TABLE}.unique_key ;;
      description: "unique key of the model; month and department"
    }
    dimension: is_ai_role {
      label: "Is AI Role?"
      group_label: "1 -  Department"
      type: yesno
      sql: ${TABLE}.is_ai_role ;;
      description: "Indicates if the role is an AI roles"
    }
    dimension: is_active_role_type {
      label: "Is Active Role Type?"
      group_label: "1 -  Department"
      type: yesno
      sql: ${TABLE}.is_active_role_type ;;
      description: "Indicates if the role type actively contributes to workload."
    }
    dimension: role_type {
      label: "Role Type"
      group_label: "1 -  Department"
      type: string
      sql: ${TABLE}.role_type ;;
      description: "Cleaned job title. If there are less than 3 people with this role title in this department, then this is categorised at 'other' to protect the data"
    }
    dimension: department {
      label: "Department"
      group_label: "1 -  Department"
      type: string
      sql: ${TABLE}.department ;;
      description: "Company departments, this is normally a tier 3 department, but sometimes takes Tier 2."
    }
    dimension: subteam {
      label: "Subteam"
      group_label: "1 -  Department"
      type: string
      sql: ${TABLE}.subteam ;;
      description: "Subteam of the ops department."
    }
    dimension: headcount {
      label: "Headcount #"
      group_label: "1 -  Department"
      type: number
      sql: ${TABLE}.headcount ;;
      description: "Total headcount in this role type in this month"
    }
    dimension: new_starters {
      label: "New Starters #"
      group_label: "1 -  Department"
      type: number
      sql: ${TABLE}.new_starters ;;
      description: "Number of people who started in this role type this month"
    }
    dimension: terminated_workers {
      label: "Terminated Workers #"
      group_label: "1 -  Department"
      type: number
      sql: ${TABLE}.terminated_workers ;;
      description: "Number of people who were terminated in this role type this month"
    }
    dimension: worker_cost_usd {
      label: "Workers Cost (USD) Total"
      group_label: "1 -  Department"
      type: number
      sql: ${TABLE}.worker_cost_usd ;;
      description: "Total cost of workers in this department and role type in this month, in USD"
    }
    dimension: ai_cost_usd {
      label: "AI Cost (USD) Total"
      group_label: "1 -  Department"
      type: number
      sql: ${TABLE}.ai_cost_usd ;;
      description: "Total cost of AI for support cases in this department in this month, in USD"
    }
    dimension: total_cost_usd {
      label: "Total Cost (USD)"
      group_label: "1 -  Department"
      type: number
      sql: ${TABLE}.total_cost_usd ;;
      description: "Total cost of AI and workers for support cases in this department in this month, in USD"
    }
    dimension: prm_portal_tasks {
      label: " 0 - PRM Portal Tasks Total"
      group_label: "3 -  Workload"
      type: number
      sql: ${TABLE}.prm_portal_tasks ;;
      description: "Number of PRM portal workload tasks that are completed by this department in this month"
    }
    dimension: admin_tasks {
      label: " 0 - Admin Tasks Total"
      group_label: "3 -  Workload"
      type: number
      sql: ${TABLE}.admin_tasks ;;
      description: "Number of admin workload tasks that are completed by this department in this month"
    }
    dimension: zendesk_tasks {
      label: " 0 - Zendesk Tasks Total"
      group_label: "3 -  Workload"
      type: number
      sql: ${TABLE}.zendesk_tasks ;;
      description: "Number of zendesk workload tasks that are completed by this department in this month"
    }
    dimension: jira_tasks {
      label: " 0 - Jira Tasks Total"
      group_label: "3 -  Workload"
      type: number
      sql: ${TABLE}.jira_tasks ;;
      description: "Number of jira workload tasks that are completed by this department in this month"
    }
    dimension: workbench_tasks {
      label: " 0 - Workbench Tasks Total"
      group_label: "3 -  Workload"
      type: number
      sql: ${TABLE}.workbench_tasks ;;
      description: "Number of workbench workload tasks that are completed by this department in this month"
    }
    dimension: slack_tasks {
      label: " 0 - Slack Tasks Total"
      group_label: "3 -  Workload"
      type: number
      sql: ${TABLE}.slack_tasks ;;
      description: "Number of Slack workload tasks that are completed by this department in this month"
    }
    dimension: tasks {
      label: " 0 - All Tasks Total"
      group_label: "3 -  Workload"
      type: number
      sql: ${TABLE}.tasks ;;
      description: "Number of all workload tasks that are completed by this department in this month"
    }
    dimension: support_cases {
      hidden: yes
      label: " 0 - Support Cases Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.support_cases ;;
      description: "Number of support cases solved by this department and role type. This is the total number of support cases in the month, spread evenly across the roles."
    }
    dimension: email_support_cases {
      hidden: yes
      label: "1 - Support Cases Email Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.email_support_cases ;;
      description: "Number of support cases started in email, solved by this department and role_type. This is the total number of support cases in the month, spread evenly across the roles."
    }
    dimension: native_messaging_support_cases {
      hidden: yes
      label: "1 -Support Cases Chat Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.native_messaging_support_cases ;;
      description: "Number of support cases started in native messaging, solved by this department and role type. This is the total number of support cases in the month, spread evenly across the roles."
    }
    dimension: voice_support_cases {
      hidden: yes
      label: "1 -Support Cases Voice Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.voice_support_cases ;;
      description: "Number of support cases started in voice, solved by this department and role type. This is the total number of support cases in the month, spread evenly across the roles."
    }
    dimension: slack_support_cases {
      hidden: yes
      label: "1 -Support Cases Slack Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.slack_support_cases ;;
      description: "Number of support cases started in slack, solved by this department"
    }
    dimension: social_media_support_cases {
      hidden: yes
      label: "1 - Support Cases Social Media Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.social_media_support_cases ;;
      description: "Number of support cases started in social media, solved by this department and role type. This is the total number of support cases in the month, spread evenly across the roles."
    }
    dimension: mobile_support_cases {
      hidden: yes
      label: "1 - Support Cases Mobile Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.mobile_support_cases ;;
      description: "Number of support cases started in mobile, solved by this department and role type. This is the total number of support cases in the month, spread evenly across the roles."
    }
    dimension: wechat_support_cases {
      hidden: yes
      label: "1 - Support Cases wechat Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.wechat_support_cases ;;
      description: "Number of support cases started in wechat, solved by this department and role type. This is the total number of support cases in the month, spread evenly across the roles."
    }
    dimension: google_rcs_support_cases {
      hidden: yes
      label: "1 - Support Cases Google RCS Total"
      group_label: "2 -  Support"
      type: number
      sql: ${TABLE}.google_rcs_support_cases ;;
      description: "Number of support cases started in Google RCS, solved by this department and role type. This is the total number of support cases in the month, spread evenly across the roles."
    }
    dimension_group: month {
      label: "Reported"
      group_label: "0 -  Timeframe"
      type: time
      timeframes: [
        month,
        quarter,
        year
      ]
      sql: ${TABLE}.month ;;
      description: "The month being tracked"
    }
#}
  }
