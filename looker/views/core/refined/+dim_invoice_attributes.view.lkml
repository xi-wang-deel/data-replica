include: "../base/dim_invoice_attributes.view.lkml"
include: "../base/fact_invoices.view.lkml"

view: +dim_invoice_attributes {

##################
#---DIMENSIONS---#
##################

  dimension: days_since_due_date {
    group_label: "»Credit Control"
    type: number
    sql: case when ${fact_invoices.payment_method_type} = 'pull' then datediff(day, coalesce(${dim_invoice_attributes.first_child_due_time}, ${dim_invoice_attributes.first_due_time}), coalesce(${fact_invoices.paid_time}, current_timestamp()))
              when ${fact_invoices.payment_method_type} = 'push' and ${fact_invoices.is_net_payment_terms} = false then datediff(day, coalesce(${dim_invoice_attributes.first_child_due_time}, ${dim_invoice_attributes.first_due_time}), coalesce(${fact_invoices.money_received_time}, current_timestamp()))
              when ${fact_invoices.payment_method_type} = 'push' and ${fact_invoices.is_net_payment_terms} = true then datediff(day, coalesce(${fact_invoices.money_received_time}, current_timestamp()), ${fact_invoices.due_date_time})
              else datediff(day, ${fact_invoices.due_date_time}, coalesce(${fact_invoices.money_received_time}, current_timestamp())) end;; #separate logic for NetX requested in DR-14509
    description: "Overdue limit for pending invoices"
  }

  dimension: days_paid_before_due {
    description: "Days between the first_due_time and:
    * for pull methods —> paid_time
    * for push methods —> money_received_time"
    type: number
    sql: case when ${fact_invoices.payment_method_type} = 'pull' then datediff(day, ${fact_invoices.paid_time}, coalesce(${dim_invoice_attributes.first_child_due_time}, ${dim_invoice_attributes.first_due_time}))
              when ${fact_invoices.payment_method_type} = 'push' and ${fact_invoices.is_net_payment_terms} = false then datediff(day, ${fact_invoices.money_received_time}, coalesce(${dim_invoice_attributes.first_child_due_time}, ${dim_invoice_attributes.first_due_time}))
              when ${fact_invoices.payment_method_type} = 'push' and ${fact_invoices.is_net_payment_terms} = true then datediff(day, ${fact_invoices.money_received_time}, ${fact_invoices.due_date_time}) end;; #separate logic for NetX requested in DR-14509
  }

  dimension: is_paid_on_time {
    group_label: "»Parent invoice dimensions"
    type: yesno
    sql: case when ${days_paid_before_due} >= 0 then true else false end ;;
    description: "Payment initiated before < first_due_date (min due_date of child invoices)"
  }

  dimension: days_paid_before_due_cutoff {
    description: "Grouping category for days paid before due cutoff"
    type: string
    sql: case
          when ${days_paid_before_due} > 0 then '1) before due date'
          when ${days_paid_before_due} = 0 then '2) on due date'
          else '3) after due date'
        end ;;
  }

  dimension: was_remediated_before_payment {
    type: yesno
    description: "Flag for invoices that were remediated before payment"
    sql:
         case
          when
            ${fact_invoices.type} = 'PAYMENT'
            and ${fact_invoices.status} = 'credited'
            and ${fact_invoices.skipped_reason} is not null
            and ${fact_invoices.is_parent_invoice} = FALSE
            and ${fact_invoices.admin_invoice_cycle_type} = 'cycle'
          then true else false end ;;
  }

  ##################
  #---MEASURES---#
  ##################

  measure: count_not_late_paid {
    description: "Count of invoices where days_paid_before_due >= 0"
    type: count_distinct
    sql: ${invoice_id};;
    filters: [is_paid_on_time: "yes"]
    drill_fields: [fact_invoices.detail*]
  }

  measure: count_late_payer_organization {
    description: "Distinct count of organization_id when days_paid_before_due < 0"
    type: count_distinct
    sql: case
          when ${days_paid_before_due} < 0 then ${fact_invoices.organization_id}
        end;;
    drill_fields: [fact_invoices.detail*]
  }

  measure: count_eor_invoices {
    description: "Count of invoices where is_eor_invoice = Yes"
    type: sum
    sql: case
          when ${is_eor_invoice} then 1
          else 0
        end;;
    drill_fields: [fact_invoices.detail*]
  }


}
