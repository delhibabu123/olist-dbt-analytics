{{
    config(materialized='incremental',
           unique_key='order_id'
           )
}}

with orders as (
      select * from {{ref('stg_olist__orders')}}
      {% if is_incremental() %}
           where order_purchase_timestamp > (select max(order_purchase_timestamp) from {{this}})
      {% endif %}
),

order_items as (
    select
        order_id,
        count(*) as total_items,
        sum(price) as total_item_price,
        sum(freight_value) as total_freight_value
        from {{ref('stg_olist__order_items')}}
        group by 1
),
order_payments as (
    select
       order_id,
       sum(payment_value) as total_payment_value,
       max(payment_installments) as max_installments
       from {{ref('stg_olist__order_payments')}}
       group by 1
)

select
   o.order_id,
   o.customer_id,
   o.order_status,
   o.order_purchase_timestamp,
   o.order_approved_at,
   o.order_delivered_carrier_date,
   o.order_delivered_customer_date,
   o.order_estimated_delivery_date,
   coalesce(oi.total_items,0) as total_items,
   coalesce(oi.total_item_price,0) as total_item_price,
   coalesce(oi.total_freight_value,0) as total_freight_value,
   coalesce(op.total_payment_value,0) as total_payment_value,
   op.max_installments
from orders o
left join order_items oi
   on o.order_id=oi.order_id
left join order_payments op
   on o.order_id=op.order_id
