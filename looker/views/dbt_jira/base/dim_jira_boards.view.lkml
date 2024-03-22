view: dim_jira_boards {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_jira.dim_jira_boards
    -- if prod -- analytics.dbt_jira.dim_jira_boards
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/30/23;;
## Updated date:11/30/23;;
## Description:'"Dim Jira Boards" links boards to issues in a many-to-many relationship. JIRA Boards can aggregate several Projects and their JIRA Issues. Jira Boards play a crucial role in managing projects. They can aggregate tasks from multiple projects and facilitate a many-to-many relationship with issues. While a Jira project contains all the tasks needed for a specific goal, a Jira board is the dynamic tool used to oversee these tasks from creation to completion. Boards are versatile tools, adapting to different team working styles. For instance: Scrum Teams: Use the board to display a prioritized set of issues committed to completing within a sprint. Other issues reside in the backlog. Kanban Teams: Employ the board as their work management tool for all issues, guiding each issue through columns from creation to completion. Large Projects or Multiple Workstreams: Utilize multiple or cross-project boards to effectively track and manage various types of work. These boards come in different types such as Kanban, Scrum, Simple, or null, allowing teams to choose the most suitable approach for their unique workflows.';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: issue_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: board_id {
    type: number
    hidden: yes
    sql: ${TABLE}.board_id ;;
    description: "Is the Database Unique Identifier for each JIRA Board."
  }

  dimension: board_name {
    type: string
    sql: ${TABLE}.board_name ;;
    description: "Is the Display Name assigned to each JIRA Board by the Creator"
  }

  dimension: board_type {
    type: string
    sql: ${TABLE}.board_type ;;
    description: "Is the type or style of the board. Can be either scrum, simple or kanban."
  }

#}


}
