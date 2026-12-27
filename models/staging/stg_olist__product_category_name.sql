with source as (
    select * from {{ source('olist_raw', 'OLIST_PRODUCT_CATEGORY_NAME') }}
),

renamed as (
    select
        product_category_name,
        product_category_name_english
    from source
)

select * from renamed
