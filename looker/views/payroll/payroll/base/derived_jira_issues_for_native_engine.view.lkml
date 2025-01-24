view: derived_jira_issues_for_native_engine {
  derived_table: {
    sql: with jira_issues as (
      select
              issue_id,
              parent_id,
              epic_issue_id,
              case
                  when left(project_key,3) = 'NCB' then 'BUILD'
                  when left(project_key,3) = 'PPB' then 'PRE-BUILD'
                  when left(project_key,3) = 'POI' then 'IMPLEMENTATION'
                  when left(project_key,3) = 'PII' or left(project_key,3) = 'GSP' then 'INTEGRATION'
              end as project_stage,
              case
                  when epic_name ilike '%pre%' then 'PRE-BUILD'
                  when epic_name ilike '%build%' then 'BUILD'
                  when epic_name ilike '%integrat%' then 'INTEGRATION'
                  when epic_name ilike '%real time%' then 'REAL TIME PAYROLL'
                  when epic_name ilike '%implement%' then 'IMPLEMENTATION'
                  else 'OTHER'
              end as epic_stage,
              epic_name ilike '%EOR%' as eor_epic,
              epic_name ilike '%GP%' as gp_epic,
              epic_name ilike '%SaaS%' as saas_epic,
              case
                  when eor_epic and gp_epic then 'EOR + GP'
                  when eor_epic then 'EOR'
                  when gp_epic then 'GP'
                  when saas_epic then 'SAAS'
                  else 'ALL'
              end as epic_phase,
              issue_key,
              -- LEFT(epic_name, POSITION(' |' IN epic_name) - 1) AS country,
              -- SPLIT_PART('CAN-ES-EOR', '-', 1) AS substring,
              CASE
                  WHEN POSITION('|' IN epic_name) > 0 THEN RTRIM(SPLIT_PART(epic_name, '|', 1))
                  WHEN POSITION('-' IN epic_name) > 0 THEN RTRIM(SPLIT_PART(epic_name, '-', 1))
                  ELSE 'OTHER'
              END AS country_v1,
              case
                  when country_v1 = 'CAN' then 'CA'
                  else country_v1
              end as country,
              issue_summary,
              issue_description,
              project_key,
              project_name,
              assignee_name,
              priority,
              issue_type,
              status_name,
              epic_name,
              epic_key,
              pf_description,
              labels_array,
              created_at,
              resolved_at,
              hours_to_resolution,
              days_open,
              due_date,
              case
                  when ARRAY_TO_STRING(labels_array, ',') ILIKE '%GP%' then 'GP'
                  when ARRAY_TO_STRING(labels_array, ',') ILIKE '%EOR%' then 'EOR'
                  when ARRAY_TO_STRING(labels_array, ',') ILIKE '%SaaS%' then 'SAAS'
                  else 'OTHER'
              end as task_phase,
              country||'-'||epic_phase as country_phase
          from
              analytics.jira.fact_jira_issues
          where
              left(project_key,3) in ('NCB','PPB','POI','PII','GSP','DPI','PPC')
              -- and issue_type = 'Story' -- change to epic if required
              -- need to remove the template epics
              and epic_name not ilike '%template%'
      )

      -- Query for the general report
      select
      *
      from
      jira_issues
      where
      1=1
      and issue_type = 'Story' -- change to epic if required
      -- and country = 'CA'
      -- and epic_stage like 'INTEGR%'
      order by
      country,
      epic_stage,
      epic_phase
      ;;
  }


  dimension: issue_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.issue_id ;;
  }

  dimension: parent_id {
    type: string
    sql: ${TABLE}.parent_id ;;
  }

  dimension: epic_issue_id {
    type: string
    sql: ${TABLE}.epic_issue_id ;;
  }

  dimension: project_stage {
    type: string
    sql: ${TABLE}.project_stage ;;
  }

  dimension: epic_stage {
    type: string
    sql: ${TABLE}.epic_stage ;;
  }

  dimension: eor_epic {
    type: string
    sql: ${TABLE}.eor_epic ;;
  }

  dimension: gp_epic {
    type: string
    sql: ${TABLE}.gp_epic ;;
  }

  dimension: saas_epic {
    type: string
    sql: ${TABLE}.saas_epic ;;
  }

  dimension: epic_phase {
    type: string
    sql: ${TABLE}.epic_phase ;;
  }

  dimension: issue_key {
    type: string
    sql: ${TABLE}.issue_key ;;
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
  }

  dimension: issue_summary {
    type: string
    sql: ${TABLE}.issue_summary ;;
  }

  dimension: issue_description {
    type: string
    sql: ${TABLE}.issue_description ;;
  }

  dimension: project_key {
    type: string
    sql: ${TABLE}.project_key ;;
  }

  dimension: project_name {
    type: string
    sql: ${TABLE}.project_name ;;
  }

  dimension: assignee_name {
    type: string
    sql: ${TABLE}.assignee_name ;;
  }

  dimension: priority {
    type: string
    sql: ${TABLE}.priority ;;
  }

  dimension: issue_type {
    type: string
    sql: ${TABLE}.issue_type ;;
  }

  dimension: status_name {
    type: string
    sql: ${TABLE}.status_name ;;
  }

  dimension: status_category {
    type: string
    sql: case when ${TABLE}.status_name in ('To Do', 'Open', 'Backlog', 'Reopened') then '⚪  To Do'
              when ${TABLE}.status_name in ('In Progress', 'In  Progress', 'Ready to Deploy', 'In Review') then '🟡 In Progress'
              when ${TABLE}.status_name in ('Blocked', 'On Hold') then '🔴 Blocked'
              when  ${TABLE}.status_name in ('Done', 'Closed', 'Resolved', 'Declined') then '✅ Completed'
              else 'Other' end;;
  }

  dimension: status_sort {
    type: string
    sql: case when ${TABLE}.status_name in ('To Do', 'Open', 'Backlog', 'Reopened') then 1
              when ${TABLE}.status_name in ('In Progress', 'In  Progress', 'Ready to Deploy', 'In Review') then 2
              when ${TABLE}.status_name in ('Blocked', 'On Hold') then 3
              when  ${TABLE}.status_name in ('Done', 'Closed', 'Resolved', 'Declined') then 4
              else 5 end;;
  }

  dimension: epic_name {
    type: string
    sql: ${TABLE}.epic_name ;;
  }

  dimension: epic_key {
    type: string
    sql: ${TABLE}.epic_key ;;
  }

  dimension: pf_description {
    type: string
    sql: ${TABLE}.pf_description ;;
  }

  dimension: labels_array {
    type: string
    sql: ${TABLE}.labels_array ;;
  }

  dimension_group: issue_created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
  }

  dimension_group: issue_resolved_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.resolved_at ;;
  }

  dimension: hours_to_resolution {
    type: number
    sql: ${TABLE}.hours_to_resolution ;;
  }

  dimension: days_open {
    type: number
    sql: ${TABLE}.days_open ;;
  }

  dimension_group: issue_due_date {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.due_date ;;
  }

  dimension: task_phase {
    type: string
    sql: ${TABLE}.task_phase ;;
  }

  dimension: country_phase {
    type: string
    sql: ${TABLE}.country_phase ;;
  }




}
