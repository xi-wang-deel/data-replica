view: dim_jira_boards {
  sql_table_name: "DBT_JIRA"."DIM_JIRA_BOARDS"
          ;;

    dimension: issue_id {
      type: number
      primary_key: yes
      sql: ${TABLE}."ISSUE_ID" ;;
      description: "JIRA Primary Key identifier"
    }

    dimension: board_id {
      type: number
      sql: ${TABLE}."BOARD_ID" ;;
      description: "Unique identifier of each JIRA Board"
    }

    dimension: board_name {
      view_label: "Board Name"
      type: string
      sql: ${TABLE}."BOARD_NAME" ;;
      description: "Name assigned to each Board by Creator"
    }

    dimension: board_type {
      view_label: "Board Type"
      type: string
      sql: ${TABLE}."BOARD_TYPE" ;;
      description: "Board Style (Kanban, Scrum, Simple or null)"
    }
  }
