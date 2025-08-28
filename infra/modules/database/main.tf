resource "aws_glue_catalog_database" "devopstest_database" {
    name = "${var.database_name}_database"
    create_table_default_permission {
        permissions = ["SELECT"]

        principal {
            data_lake_principal_identifier = "IAM_ALLOWED_PRINCIPALS"
        }
    }
}

resource "aws_glue_catalog_table" "devopstest_table" {
    name          = "${var.database_name}_table"
    database_name = aws_glue_catalog_database.devopstest_database.name
    table_type    = "EXTERNAL_TABLE"

    storage_descriptor {
        location      = "s3://devoptest-mockdata/mock-data/" 
        input_format  = "org.apache.hadoop.mapred.TextInputFormat"
        output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"
        compressed    = false

        ser_de_info {
            serialization_library = "org.openx.data.jsonserde.JsonSerDe"
        }

        columns {
            name = "cpu_utilization"
            type = "bigint"
        }
        columns {
            name = "memory_utilization"
            type = "bigint"
        }
        columns {
            name = "disk_space_utilization"
            type = "bigint"
        }
    }
}