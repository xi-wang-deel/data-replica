{% docs contract_type %}
	
Current contract type. One of the following values:

| status                      | definition                                       |
|-----------------------------|--------------------------------------------------|
| commission                  | Contract based on the commission model           |
| employee                    | Employee agreement between the EOR and the employee |
| eor                         | Contract between the client and the EOR          |
| ongoing_time_based          | Contracts that have a fixed rate on every payment cycle |
| pay_as_you_go_time_based    | Contract with time sheet every payment cycle     |
| payg_milestones             | Contract with milestones that are paid as they get completed |
| payg_tasks                  | Contract with submitted work every payment cycle |
| milestones                  | archived |
| time_based                  | archived                                             |
| unknown                     | archived                                             |
|                             | TODO                                             |

{% enddocs %}

{% docs contract_status %}
	
Current contract status. One of the following values: 
<!--- TODO: alphabetical or process order? -->

| status                            | definition                                       |
|-----------------------------------|--------------------------------------------------|
| new                               |                                                  |
| under_review                      |                                                  |
| waiting_for_employee_contract     |                                                  |
| waiting_for_client_sign           |                                                  |
| waiting_for_contractor_sign       |                                                  |
| waiting_for_eor_sign              |                                                  |
| waiting_for_employee_sign         |                                                  |
| processing_payment                |                                                  |
| awaiting_deposit_paymen           |                                                  |
| in_progress                       |                                                  |
| rejected                          |                                                  |
| waiting_for_client_payment        |                                                  |
| user_cancelled                    |                                                  |
| cancelled                         |                                                  |
| completed                         |                                                  |

{% enddocs %}

{% docs invoice_status %}
	
Current invoice status. One of the following values: 

| status                            | definition                                       |
|-----------------------------------|--------------------------------------------------|
| cancelled                         |                                                  |
| failed                            |                                                  |
| open                              |                                                  |
| paid                              |                                                  |
| pending                           |                                                  |
| preprocessing                     |                                                  |
| processing                        |                                                  |
| skipped                           |                                                  |
| new                               |                                                  |

{% enddocs %}