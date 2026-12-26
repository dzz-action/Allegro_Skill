; export_ibom.il
; One-step Allegro JSON export and InteractiveHtmlBom generation.

axlCmdRegister("export ibom" 'EIB_exportIbom ?cmdType "general")
axlCmdRegister("exportIbom" 'EIB_exportIbom ?cmdType "general")

EIB_PYTHON_EXE = "C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/.venv/Scripts/python.exe"
EIB_GENERATOR = "C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/InteractiveHtmlBom/InteractiveHtmlBom/generate_interactive_bom.py"

procedure( EIB_quotePath( path )
    strcat( "\"" path "\"" )
)

procedure( EIB_jsonToHtmlName( jsonName )
    let( ( parts baseName )
        parts = parseString( jsonName "." )
        baseName = car( parts )
        strcat( baseName "_ibom.html" )
    )
)

procedure( EIB_writeBatchFile( jsonFile ibomDir batFile logFile )
    let( ( outPort )
        outPort = outfile( batFile )

        when( outPort
            fprintf( outPort "@echo off\n" )
            fprintf( outPort "echo ===== InteractiveHtmlBom %%date%% %%time%% > \"%s\"\n" logFile )
            fprintf( outPort "echo JSON: %s >> \"%s\"\n" jsonFile logFile )
            fprintf( outPort "echo Output: %s >> \"%s\"\n" ibomDir logFile )
            fprintf( outPort "\"%s\" \"%s\" \"%s\" --dest-dir \"%s\" --name-format \"%%%%f_ibom\" --show-fabrication --layer-view FB --checkboxes \"Sourced,Placed\" --dnp-field DNP --no-browser >> \"%s\" 2>&1\n" EIB_PYTHON_EXE EIB_GENERATOR jsonFile ibomDir logFile )
            fprintf( outPort "echo ExitCode: %%ERRORLEVEL%% >> \"%s\"\n" logFile )
            fprintf( outPort "exit /b %%ERRORLEVEL%%\n" )
            close( outPort )
        )

        outPort
    )
)

procedure( EIB_runGeneratorForFile( jsonFile ibomDir batFile logFile )
    let( ( command result )
        EIB_writeBatchFile( jsonFile ibomDir batFile logFile )

        command = buildString(
            list(
                "cmd /c call"
                EIB_quotePath( batFile )
            )
            " "
        )

        printf( "Running InteractiveHtmlBom:\n%s\n" command )
        result = shell( command )
        result
    )
)

procedure( EIB_exportIbom()
    let( ( workingDir designName ibomDir logFile batFile files file subStrings jsonFile htmlFile result successCount failCount )
        workingDir = getWorkingDir()
        designName = axlCurrentDesign()
        ibomDir = buildString( list( workingDir "ibom" ) "/" )
        logFile = strcat( ibomDir "/interactivehtmlbom.log" )
        batFile = strcat( ibomDir "/run_interactivehtmlbom.bat" )
        successCount = 0
        failCount = 0

        printf( "Exporting Allegro JSON for InteractiveHtmlBom...\n" )
        exportJson()

        unless( isDir( ibomDir )
            createDir( ibomDir )
        )

        if( isDir( "json" ) then
            files = getDirFiles( "json" )

            foreach( file files
                subStrings = parseString( file "." )

                when( car( last( subStrings ) ) == "json"
                    jsonFile = buildString( list( workingDir "json" file ) "/" )
                    htmlFile = buildString( list( ibomDir EIB_jsonToHtmlName( file ) ) "/" )
                    result = EIB_runGeneratorForFile( jsonFile ibomDir batFile logFile )

                    if( isFile( htmlFile ) then
                        successCount = successCount + 1
                    else
                        failCount = failCount + 1
                    )
                )
            )

            if( failCount > 0 then
                axlUIConfirm( strcat( "InteractiveHtmlBom finished with errors.\n\nSucceeded: " sprintf( nil "%d" successCount ) "\nFailed: " sprintf( nil "%d" failCount ) "\n\nOutput folder:\n" ibomDir "\n\nLog file:\n" logFile ) 'error )
            else
                if( successCount > 0 then
                    axlUIConfirm( strcat( "InteractiveHtmlBom generated successfully.\n\nFiles generated: " sprintf( nil "%d" successCount ) "\nOutput folder:\n" ibomDir "\n\nLog file:\n" logFile ) 'info )
                else
                    axlUIConfirm( "JSON folder exists, but no .json files were found." 'error )
                )
            )
        else
            axlUIConfirm( "JSON export finished, but the json folder was not found." 'error )
        )
    )
)
