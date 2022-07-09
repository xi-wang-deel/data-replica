
{% docs contract_status %}

Contracts can be one of the following statuses:

| status                        | description                                |
|-------------------------------|--------------------------------------------|
| in_progress                   | Contract is in progress                    |
| waiting_for_employee_contract | Contract is waiting for employee contract  |
| awaiting_deposit_payment      | Contract is awaiting deposit payment       |
| completed                     | Contract is completed                      |
| waiting_for_client_payment    | Contract is waiting for client payment     |
| new                           | Contract is new                            |
| under_review                  | Contract is under review                   |
| processing_payment            | Contract is processing payment             |
| user_cancelled                | Contract has been cancelled by the user    |
| rejected                      | Contract has been rejected                 |
| waiting_for_eor_sign          | Contract is waiting for EOR signature      |
| waiting_for_contractor_sign   | Contract is waiting for contractor sign    |
| waiting_for_employee_sign     | Contract is waiting for employee signature |
| onboarding                    | Contract is onboarding                     |
| waiting_for_client_sign       | Contract is waiting for client signature   |

{% enddocs %}

{% docs contract_type_group %}

Contract type groups can be one of the following statuses:

| status    | description                        |
|-----------|------------------------------------|
| eor       | Contract is EOR contract           |
| milestone | Contract is milestone contract     |
| fixed     | Contract is fixed contract         |
| payg      | Contract is pay-as-you-go contract |
| other     | Contract is other type of contract |


{% enddocs %}

{% docs new_or_renewal_payment %}

Contract new_or_renewal_payment can be one of the following statuses:

| status     | description                                 |
|------------|---------------------------------------------|
| no_payment | Contract has not reached first payment date |
| new        | Contract has been paid once                 |
| renewal    | Contract has been paid more than once       |


{% enddocs %}