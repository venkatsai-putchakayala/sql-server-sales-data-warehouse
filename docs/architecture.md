# Architecture

## System context

The warehouse integrates two file-based source systems:

- **CRM**: customer, product, and sales extracts
- **ERP**: customer demographics, location, and product category extracts

```mermaid
flowchart LR
    subgraph Sources
        CRM[CRM CSV files]
        ERP[ERP CSV files]
    end

    subgraph SQL_Server[SQL Server: SalesDataWarehouse]
        B[Bronze schema\n6 raw tables]
        S[Silver schema\n6 cleaned tables]
        G[Gold schema\n2 dimensions + 1 fact view]
        A[Audit schema\nETL run history]
    end

    CRM --> B
    ERP --> B
    B --> S
    S --> G
    B -. metrics .-> A
    S -. metrics .-> A
    G --> BI[Ad-hoc SQL / BI tools]
```

## Processing pattern

The pipeline is a batch-oriented full refresh:

1. Bronze tables are truncated.
2. CSV files are bulk-loaded into Bronze.
3. Silver tables are truncated.
4. Silver transformations rebuild the cleaned layer.
5. Gold views expose the current business model.
6. Validation scripts check uniqueness and relationships.

The Bronze and Silver procedures run inside explicit transactions. A failure rolls back the layer refresh, updates the audit record, and rethrows the SQL error.

## Gold data model

```mermaid
erDiagram
    DIM_CUSTOMERS ||--o{ FACT_SALES : "customer_key"
    DIM_PRODUCTS ||--o{ FACT_SALES : "product_key"

    DIM_CUSTOMERS {
        bigint customer_key
        int customer_id
        nvarchar customer_number
        nvarchar first_name
        nvarchar last_name
        nvarchar country
        nvarchar marital_status
        nvarchar gender
        date birthdate
        date create_date
    }

    DIM_PRODUCTS {
        bigint product_key
        int product_id
        nvarchar product_number
        nvarchar product_name
        nvarchar category_id
        nvarchar category
        nvarchar subcategory
        nvarchar maintenance_required
        int cost
        nvarchar product_line
        date start_date
    }

    FACT_SALES {
        nvarchar order_number
        bigint product_key
        bigint customer_key
        date order_date
        date shipping_date
        date due_date
        int sales_amount
        int quantity
        int price
    }
```

## Why Gold uses views

The final layer is modeled as views because the project represents a current-state analytical snapshot. Views avoid another physical copy of the data and keep the final business model synchronized with Silver. In a production warehouse with history, persisted dimensions and facts would normally be preferred.
