view: qa_and_automation_kpis {
    sql_table_name: "DBT_EOR"."QA_AND_AUTOMATION_KPIS"
      ;;

    dimension: row_id {
      type: number
      primary_key: yes
      hidden:  yes
      sql: ${TABLE}.row_id ;;
    }

    dimension: cycle {
      type: string
      sql: ${TABLE}.cycle ;;
    }

    dimension: employees {
      type: number
      sql: ${TABLE}.employees ;;
    }

    dimension: ee_with_issues {
      type: number
      sql: ${TABLE}.ee_with_issues ;;
    }

    dimension: categories_with_issues {
      type: string
      sql: ${TABLE}.categories_with_issues ;;
    }

  dimension: target {
    type: number
    value_format: "0.00%"
    sql: ${TABLE}.target ;;
  }

    dimension: target_1 {
      type: number
      sql: ${TABLE}.target_1 ;;
    }


    ##########. CUSTOM DIMENSIONS.  ###########

    ##########. MEASURES.  ###########

    measure: count {
      type: count
      #drill_fields: []
    }
  }
