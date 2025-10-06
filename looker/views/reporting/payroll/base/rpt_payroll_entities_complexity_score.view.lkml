view: rpt_payroll_entities_complexity_score {
    sql_table_name: 
    -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_entities_complexity_score
    -- if prod -- analytics.rpt_payroll.rpt_payroll_entities_complexity_score
    ;;

    ##################
    #---VIEW ADMIN---#
    ##################

    #{

    ## Owner: Patricio Villanueva ;;
    ## Created date: 26/09/25;;
    ## Updated date: 26/09/25;;
    ## Description: Reporting model to present country complexity score ;;

    #}

    dimension: unique_key {
        type: string
        sql: ${TABLE}.unique_key ;;
    }

    dimension: payroll_month {
        type: string
        sql: ${TABLE}.payroll_month ;;
    }

    dimension: legal_entity_id {
        type: string
        sql: ${TABLE}.legal_entity_id ;;
    }

    dimension: average_of_total_employees {
        type: number
        sql: ${TABLE}.average_of_total_employees ;;
    }

    dimension: country_code {
        type: string
        sql: ${TABLE}.country_code ;;
    }

    dimension: cycle_type {
        type: string
        sql: ${TABLE}.cycle_type ;;
    }

    dimension: entity_complexity_score {
        type: number
        sql: ${TABLE}.entity_complexity_score ;;
    }

    dimension: entity_name {
        type: string
        sql: ${TABLE}.entity_name ;;
    }

    dimension: frequency_factor {
        type: number
        sql: ${TABLE}.frequency_factor ;;
    }

    dimension: frequency_size {
        type: number
        sql: ${TABLE}.frequency_size ;;
    }

    dimension: experience_type {
        type: string
        sql: ${TABLE}.experience_type ;;
    }

    dimension: count_published_payslips {
        type: number
        sql: ${TABLE}.count_published_payslips ;;
    }

    dimension: count_payslips_per_prm {
        type: number
        sql: ${TABLE}.count_payslips_per_prm ;;
    }
}
