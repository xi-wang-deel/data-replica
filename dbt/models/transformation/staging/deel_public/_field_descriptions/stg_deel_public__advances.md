# stg_deel_public__advances

{% docs stg_deel_public__advances__advance_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public_advances__root_advance_id %}
id of root advance in the advances chain (e.g. when user has multiple active advances)

The root advance is the first created in a given advance cycle. Subsequent advances created in the same cycle constitute the advance chain for that original "root" advance.

Each of the subsequent advances in a chain behave exactly like any other advance. The main thing about chains is that all the advances in the chain will share the same limit until the next cycle. So the sum of what amount the user can take in advance(s) in a given cycle is always under the calculated limit, be it through a single advance of a chain of X smaller ones.

Repayment-wise though, each advance in a chain is independent at the money flow level - if a client payment comes in we will try to repay all outstanding advances in the chain. Thus, you will then find separate repayment transactions for each advance in `public.transaction`
{% enddocs %}

{% docs stg_deel_public__advances__profile_id %}
References public.profile.id where profile_type = 'contractor'
{% enddocs %}

{% docs stg_deel_public__advances__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__advances__automation_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs stg_deel_public__advances__status %}
advance status: new, pending, declined, active, overdue, lost, paid

* new:

Every time an IC opens advance page we create an advance in status "new".
Every time IC changes amount on the screen, we create a new advance with status "new".
The next status could be "active", and it means the IC took the advance.
The old advance gets deleted in postgres. Even when changing to "active" we re-create the advance, so there is always a new ID involved.
Thus, there is always a max of 1 row per IC with status = new.

 * pending: before advance gets approved
 * declined: advance gets rejected for some reason - usually manually in Admin
 * active: current outstanding advance
 * overdue: advance has passed its due date
 * lost: overdue for some time, and for which we want to "give up". This status is never set in the backend code. This status is treated as overdue in all code automations, and updating to lost is left to ops either manually or through ad-hoc cleanup scripting.
 * paid: advance fully paid with fees
{% enddocs %}

{% docs stg_deel_public__advances__approval_required_reason %}
reason that manual approval is required
{% enddocs %}

{% docs stg_deel_public__advances__limit_version %}
version of the limit calculation strategy used
{% enddocs %}

{% docs stg_deel_public__advances__tos_version %}
version of the terms of service the user accepted to request the Advance
{% enddocs %}

{% docs stg_deel_public__advances__exchange_currency %}
Target currency for amount exchange from USD
{% enddocs %}

{% docs stg_deel_public__advances__advance_amount_bucket %}
Advance amount bucket label, e.g. 1001-2000, etc
{% enddocs %}

{% docs stg_deel_public__advances__origin %}
origin identifier of creation, for analytics purposes
{% enddocs %}

{% docs stg_deel_public__advances__limit_amount %}
maximum advance amount that was available at the moment of request
{% enddocs %}

{% docs stg_deel_public__advances__purchased_amount %}
Total amount the user has to repay in contract's currency
{% enddocs %}

{% docs stg_deel_public__advances__advance_amount %}
Total the user would like to borrow in contract's currency
{% enddocs %}

{% docs stg_deel_public__advances__discount_rate %}
Rate of cost of the advance
{% enddocs %}

{% docs stg_deel_public__advances__discount_amount %}
Total cost of the advance for the user in contract's currency
{% enddocs %}

{% docs stg_deel_public__advances__exchange_amount %}
Amount after exchange from USD into target currency
{% enddocs %}

{% docs stg_deel_public__advances__exchange_rate %}
Exchange rate from USD to target currency
{% enddocs %}

{% docs stg_deel_public__advances__agreed_at %}
timestamp when contractor agreed advance contract
{% enddocs %}

{% docs stg_deel_public__advances__pending_at %}
timestamp when advance sent to review
{% enddocs %}

{% docs stg_deel_public__advances__approved_at %}
timestamp when advance approved
{% enddocs %}

{% docs stg_deel_public__advances__settled_at %}
timestamp when advance is settled
{% enddocs %}

{% docs stg_deel_public__advances__declined_at %}
timestamp when advance is declined
{% enddocs %}

{% docs stg_deel_public__advances__due_date %}
timestamp when advance should be repaid
{% enddocs %}

{% docs stg_deel_public__advances__created_at %}
Timestamp when the advance record was created
{% enddocs %}

{% docs stg_deel_public__advances__updated_at %}
Timestamp when the advance record was last updated
{% enddocs %}

{% docs stg_deel_public__advances___fivetran_deleted %}
Whether or not the record has been deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__advances___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}