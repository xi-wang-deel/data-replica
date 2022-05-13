select
    c.id as card_id,
    c.createdat::date as created_date
from
    raw.deel_cards.cards c
    join raw.deel_cards.users uc
        on c.userid = uc.id
where
    c.deletedat is null
    and uc.serviceid = 4
    and c._fivetran_deleted = false
    and uc._fivetran_deleted = false
    and c.createdat > '2021-01-01'
    and date_trunc('month', c.createdat) < date_trunc('month', current_date)
    and not exists (select 1 from raw.deel_accounting.journalentries j where type = 'CARD_ORDERED' and try_cast(j.reference as int) = c.id)