  view: tickets_first_ever_assignee {
    view_label: "Tickets First Ever Assignee"
    derived_table: {
     sql: with base as
       (SELECT
       tfh.ticket_id
       ,tfh.value
       ,u.name
       ,u.support_team_lead
       ,u.pod_affiliation
       ,u.User_age
       ,u.agent_cohort
       ,u.agent_cohort_starting_flag
       ,(case when field_name = 'assignee_id' then updated else null end) AS initially_assigned
       FROM dbt_zendesk_support.zd_tickets_field_history as tfh
       LEFT JOIN dbt_zendesk_support.zd_users u on u.id = try_cast(tfh.value as integer)
       where field_name = 'assignee_id'
       and value is not null
       and u.role in ('agent')

       )
   select ticket_id, value , name, support_team_lead, pod_affiliation, User_age, agent_cohort, agent_cohort_starting_flag, initially_assigned
   from (select
         ticket_id, value , name, support_team_lead, pod_affiliation, User_age, agent_cohort, agent_cohort_starting_flag, initially_assigned, min(initially_assigned) over (partition by ticket_id) as min_assigned
         from base ) a
   where initially_assigned = min_assigned
   and name is not null
   ;;
    }


    dimension: ticket_id {
      type: number
      sql: ${TABLE}.ticket_id ;;
      hidden: yes
      primary_key: yes
    }

    dimension: first_ever_assignee_id {
      type: number
      hidden:  yes
      sql: ${TABLE}.value ;;
      description: "1st assignee assigned to ticket"
    }

    dimension: first_ever_assignee_name {
      type: string
      sql: ${TABLE}.name ;;
      description: "The 1st ever assignee name"
    }

    dimension: support_team {
      type: string
      sql: ${TABLE}.support_team_lead ;;
      description: "Agents CX Support Team"
    }

    dimension: pod_affiliation {
      type: string
      sql: ${TABLE}.pod_affiliation ;;
      description: "Agents CX POD Team"
    }

    dimension: agent_age {
      type: string
      sql: ${TABLE}.User_age ;;
      description: "Agents CX Age in Team"
    }

    dimension_group: agent_cohort {
      type: time
      sql: ${TABLE}.agent_cohort ;;
      description: "Agents CX Cohort in Team"
    }

    dimension_group: agent_cohort_starting_flag {
      type: time
      hidden:yes
      sql: ${TABLE}.agent_cohort_starting_flag ;;
      description: "Agents CX Cohort in Team"
    }

    dimension: assigned_agent_cohort_flag {
    type: yesno
    sql:  case
              when ${TABLE}.agent_cohort_starting_flag < ${tickets.created_raw}  then 'true'
              else 'false'
          end;;
  }

    dimension_group: agent_cohort_week_number {
      type: duration
      intervals: [week]
      sql_start: ${agent_cohort_starting_flag_raw};;
      sql_end: ${tickets.created_raw};;
      description: "The week age between the Agent finished Oboarding and the tickets creation"
    }

  }
