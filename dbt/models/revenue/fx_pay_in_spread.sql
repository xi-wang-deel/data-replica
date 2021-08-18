{{config({
    "materialized": "table",
    "database": "transformation",
    "schema": "revenue"
  })
}}

--select 'fxPayinSpread' as type, 800 as amount_usd


const sql = require('sql-template-strings');

const createQuery = require('../createQuery');
const mergeQueries = require('../mergeQueries');

const fxPayingSpread = () => {
    const versionFilter = {fromDate: '1900-01-01', toDate: '2020-09-09'}; // overlap with next func is ok

    return createQuery(
        (filter) =>
            sql`
            SELECT
                t.id AS "internalTransactionId",
                t.created_at AS "transactionAt",
                t.amount::float
                /
                COALESCE(
                    (i.rates -> 'rates' ->> i.payment_currency)::float,
                    1
                )
                *
                COALESCE(
                    (i.rates -> 'risks' ->> i.payment_currency)::float,
                    (i.rates ->> 'risk')::float,
                    0
                ) AS amount,
                'USD' AS currency,
                'fxPayinSpread' AS type,
                i.user_id as "userId",
                i.paid_at as "paidAt"
            FROM
                "transaction" t
                LEFT JOIN invoice i
                    ON
                        t.id = i.internal_tx_id
            WHERE
                i.status = 'paid' AND
                i.paid_at >= ${filter.fromDate} AND i.paid_at < ${filter.toDate} AND
                t.created_at >= ${versionFilter.fromDate} AND t.created_at < ${versionFilter.toDate} AND
                (i.exchange_fee IS NULL OR i.exchange_fee = 0) AND
                i.root_invoice_id is null AND
                i.currency <> i.payment_currency AND
                t.deleted_at IS NULL
        `
    );
};

const fxPayingSpread20200817 = () => {
    const versionFilter = {fromDate: '2020-08-17', toDate: '9999-01-01'};

    return createQuery(
        (filter) =>
            sql`
            SELECT
                t.id AS "internalTransactionId",
                t.created_at AS "transactionAt",
                i.exchange_fee
                /
                COALESCE(
                    (i.rates -> 'rates' ->> i.payment_currency)::float,
                    1
                ) AS amount,
                'USD' AS currency,
                'fxPayinSpread' AS type,
                i.user_id AS "userId",
                i.paid_at AS "paidAt"
            FROM
                "transaction" t
                LEFT JOIN invoice i
                    ON
                        t.id = i.internal_tx_id
            WHERE
                i.status = 'paid' AND
                i.paid_at >= ${filter.fromDate} AND i.paid_at < ${filter.toDate} AND
                t.created_at >= ${versionFilter.fromDate} AND t.created_at < ${versionFilter.toDate} AND
                i.root_invoice_id IS NULL AND
                i.exchange_fee > 0 AND
                t.deleted_at IS NULL
        `
    );
};

module.exports = mergeQueries(fxPayingSpread(), fxPayingSpread20200817());