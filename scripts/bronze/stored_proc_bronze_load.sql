/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files. 
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `BULK INSERT` command to load data from csv Files to bronze tables.

Parameters:
    None. 
	  This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC bronze.load_bronze;
===============================================================================

====> MY INPUT COMMENTS FOR COMPRENHENSION
Step 1: Bulk insert our dataset and TRUNCATE TABLE that removes ALL rows from the table (Clear the table completely), 
resets identity columns, load fresh data from the CSV, and is much faster than DELETE. 
This is common in data warehouse ETL pipelines, especially in the bronze layer, 
where you often reload raw data from scratch.
 
Step 2: Because we will need this code many times in our dairy work,
we have to save it to STORED PROCEDURE 
To check if it's created: DataWarehouse => Programmability => Stored Procedures

Step 3: To improve readability of our stored procedure, we have to PRINT some comments
after each task we executed using: ================EXEC bronze.load_bronze =================

Step 4: Add TRY...CATCH
To ensures error handling, data integrity, and issue logging for easier debugging

Step 5: Track ETL Duration (The time require to extract, transform and load our data
It helps identify bottlenecks, optimize performance, monitor trends, and detect issues
*/

CREATE OR ALTER PROCEDURE bronze.load_bronze AS   
BEGIN                                                                                                         -- Step 2: create stored procedure
    
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;   -- Step 5: Track ETL Duration (DECLARE start, end, batch start and batch end time)
    BEGIN TRY                                                                                                 -- Step 4: Track error handling
          SET @batch_start_time = GETDATE();                                                                  
          PRINT '================================================';                                           -- Step 3: Improve readability
	        PRINT 'Loading Bronze Layer';
	        PRINT '================================================';

	        PRINT '------------------------------------------------';
	        PRINT 'Loading CRM Tables';
	        PRINT '------------------------------------------------';

            TRUNCATE TABLE bronze.crm_cust_info;                                                               -- Step 1: Inserting our dataset using bulk insert

            -- Table 1
            SET @start_time = GETDATE();
            PRINT '>> Truncating Table: bronze.crm_cust_info';
            TRUNCATE TABLE bronze.crm_cust_info;

            PRINT '>> Inserting Data Into: bronze.crm_cust_info';
            BULK INSERT bronze.crm_cust_info
            FROM 'E:\MY_COURSES\SQL\SQL AT UDEMY\SQL_DATA_WAREHOUSE_PROJECT\datasets\source_crm\cust_info.csv'
            WITH (
                FIRSTROW = 2,
                FIELDTERMINATOR = ',',
                TABLOCK
            );
            SET @end_time = GETDATE();
            PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		        PRINT '>> -------------';

            --Table 2
            SET @start_time = GETDATE();
            PRINT '>> Truncating Table: bronze.crm_prd_info';
            TRUNCATE TABLE  bronze.crm_prd_info;

            PRINT '>> Inserting Data Into: bronze.crm_prd_info';
            BULK INSERT bronze.crm_prd_info
            FROM 'E:\MY_COURSES\SQL\SQL AT UDEMY\SQL_DATA_WAREHOUSE_PROJECT\datasets\source_crm\prd_info.csv'
            WITH (
                FIRSTROW = 2,
                FIELDTERMINATOR = ',',
                TABLOCK
            );
             SET @end_time = GETDATE();
             PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		         PRINT '>> -------------';

            --Table 3
            SET @start_time = GETDATE();
            PRINT '>> Truncating Table: bronze.crm_sales_details';
            TRUNCATE TABLE  bronze.crm_sales_details;

            PRINT '>> Inserting Data Into: bronze.crm_sales_details';
            BULK INSERT bronze.crm_sales_details
            FROM 'E:\MY_COURSES\SQL\SQL AT UDEMY\SQL_DATA_WAREHOUSE_PROJECT\datasets\source_crm\sales_details.csv'
            WITH (
                FIRSTROW = 2,
                FIELDTERMINATOR = ',',
                TABLOCK
            );
            SET @end_time = GETDATE();
            PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		        PRINT '>> -------------';

            PRINT '------------------------------------------------';
	          PRINT 'Loading ERP Tables';
	          PRINT '------------------------------------------------';

            --Table 4
            SET @start_time = GETDATE();
            PRINT '>> Truncating Table: bronze.erp_cust_az12';
            TRUNCATE TABLE  bronze.erp_cust_az12;

            PRINT '>> Inserting Data Into: bronze.erp_cust_az12';
            BULK INSERT bronze.erp_cust_az12
            FROM 'E:\MY_COURSES\SQL\SQL AT UDEMY\SQL_DATA_WAREHOUSE_PROJECT\datasets\source_erp\cust_az12.csv'
            WITH (
                FIRSTROW = 2,
                FIELDTERMINATOR = ',',
                TABLOCK
            );
            SET @end_time = GETDATE();
            PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		        PRINT '>> -------------';

            --Table 5
            SET @start_time = GETDATE();
            PRINT '>> Truncating Table: bronze.erp_loc_a101';
            TRUNCATE TABLE  bronze.erp_loc_a101;

            PRINT '>> Inserting Data Into: bronze.erp_loc_a101';
            BULK INSERT bronze.erp_loc_a101
            FROM 'E:\MY_COURSES\SQL\SQL AT UDEMY\SQL_DATA_WAREHOUSE_PROJECT\datasets\source_erp\loc_a101.csv'
            WITH (
                FIRSTROW = 2,
                FIELDTERMINATOR = ',',
                TABLOCK
            );
            SET @end_time = GETDATE();
            PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		        PRINT '>> -------------';

            --Table 6
            SET @start_time = GETDATE();
            PRINT '>> Truncating Table: bronze.erp_px_cat_g1v2';
            TRUNCATE TABLE  bronze.erp_px_cat_g1v2;

            PRINT '>> Inserting Data Into: bronze.erp_px_cat_g1v2'; -- ###
            BULK INSERT bronze.erp_px_cat_g1v2
            FROM 'E:\MY_COURSES\SQL\SQL AT UDEMY\SQL_DATA_WAREHOUSE_PROJECT\datasets\source_erp\px_cat_g1v2.csv'
            WITH (
                FIRSTROW = 2,
                FIELDTERMINATOR = ',',
                TABLOCK
            ); 
            SET @end_time = GETDATE();
		        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
		        PRINT '>> -------------';

		        SET @batch_end_time = GETDATE();
		        PRINT '=========================================='
		        PRINT 'Loading Bronze Layer is Completed';
            PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
		        PRINT '=========================================='
    END TRY
    BEGIN CATCH
      PRINT '=========================================='
	    PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
	    PRINT 'Error Message' + ERROR_MESSAGE();
	    PRINT 'Error Message' + CAST (ERROR_NUMBER() AS NVARCHAR);
	    PRINT 'Error Message' + CAST (ERROR_STATE() AS NVARCHAR);
	    PRINT '=========================================='
    END CATCH 
END 


 -- Step 6: Execute stored procedure to verify our query
 EXEC bronze.load_bronze;
