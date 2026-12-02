--
-- OpenCoreCreator.applescript Created by chris1111 on 11-9-25.
--  Base on (https://www.sonsothunder.com/devres/revolution/tutorials/StatusMenu.html).
--

property NSBundle : class "NSBundle"
property NSStatusItem : class "NSStatusItem"
property NSString : class "NSString"
property NSImage : class "NSImage"
property NSStatusBar : class "NSStatusBar"


script MenuletAppDelegate
    
    property parent : class "NSObject"
    property myMenu : missing value
    property statusItem : missing value
    property AppletIcon : missing value
    property AssistantIcon : missing value
    
    -- ===== OpenCore Creator window (runs the script options without Terminal) =====
    property mainWindow : missing value
    property logView : missing value
    property statusLabel : missing value
    property runSpinner : missing value
    property stopButton : missing value
    property optionButtons : {}
    property currentTask : missing value
    property currentTitle : ""
    property taskBusy : false
    property stopRequested : false
    property pendingData : missing value
    property logAttrs : missing value
    property infoAttrs : missing value
    property optionSymbols : {}
    property optionColors : {}
    property confirmCard : missing value
    property confirmIcon : missing value
    property confirmTitle : missing value
    property confirmBody : missing value
    property confirmPassLabel : missing value
    property confirmPassField : missing value
    property confirmError : missing value
    property confirmOKButton : missing value
    property confirmIdx : 0
    property needsPassword : false
    property packageEFIPath : ""
    property confirmMode : "build" -- "build" (OpenCore / Kexts / Update) or "pkg" (OpenCore Package)
    property dropZone : missing value
    property dropBox : missing value
    property dropLabel : missing value
    property chooseButton : missing value
    property optionList : {{"0", "Check OpenCore version"}, {"1", "Build OpenCore"}, {"2", "Check update OpenCore"}, {"3", "Update OpenCore"}, {"4", "Build Kexts OpenCore"}, {"5", "Manuel references OpenCore"}, {"PKG", "OpenCore Package"}, {"V", "View Commits OpenCore"}, {"X", "Quit (Exit)"}}
    
    on doMenuStuff:sender --  OpenCoreCreator
        showMainWindow()
    end doMenuStuff:
    
    on showMainWindow()
        if mainWindow is missing value then buildMainWindow()
        current application's NSApp's activateIgnoringOtherApps:true
        mainWindow's makeKeyAndOrderFront:me
    end showMainWindow
    
    on buildMainWindow()
        set winW to 920
        set winH to 620
        set sideW to 290
        set topBar to 28 -- title bar height (content goes under it)
        -- titled + closable + miniaturizable + resizable + full size content view
        set mainWindow to current application's NSWindow's alloc()'s initWithContentRect:{{0, 0}, {winW, winH}} styleMask:32783 backing:2 defer:false
        mainWindow's setReleasedWhenClosed:false
        mainWindow's setTitle:"OpenCore Creator"
        mainWindow's setTitlebarAppearsTransparent:true
        mainWindow's setTitleVisibility:1 -- hide the small title (the sidebar header already shows it)
        mainWindow's setMinSize:{880, 600}
        mainWindow's |center|()
        set cView to mainWindow's contentView()
        
        -- Text attributes for the log
        set monoFont to current application's NSFont's monospacedSystemFontOfSize:12 weight:0.0
        set logAttrs to current application's NSDictionary's dictionaryWithObjects:{monoFont, current application's NSColor's colorWithCalibratedWhite:0.9 alpha:1.0} forKeys:{current application's NSFontAttributeName, current application's NSForegroundColorAttributeName}
        set infoAttrs to current application's NSDictionary's dictionaryWithObjects:{monoFont, current application's NSColor's colorWithCalibratedRed:0.35 green:0.65 blue:1.0 alpha:1.0} forKeys:{current application's NSFontAttributeName, current application's NSForegroundColorAttributeName}
        
        -- Translucent sidebar (like System Settings / Finder)
        set sideBar to current application's NSVisualEffectView's alloc()'s initWithFrame:{{0, 0}, {sideW - 8, winH}}
        sideBar's setMaterial:7 -- NSVisualEffectMaterialSidebar
        sideBar's setBlendingMode:0 -- behind window
        sideBar's setState:0 -- follows window active state
        sideBar's setAutoresizingMask:16
        cView's addSubview:sideBar
        
        -- Header: app icon + title
        set appIconView to current application's NSImageView's alloc()'s initWithFrame:{{18, winH - topBar - 46}, {40, 40}}
        appIconView's setImage:(current application's NSApp's applicationIconImage())
        appIconView's setImageScaling:3 -- proportionally up or down
        appIconView's setAutoresizingMask:8
        cView's addSubview:appIconView
        
        set titleLabel to current application's NSTextField's labelWithString:"OpenCore Creator"
        titleLabel's setFont:(current application's NSFont's boldSystemFontOfSize:15)
        titleLabel's setFrame:{{66, winH - topBar - 24}, {sideW - 80, 20}}
        titleLabel's setAutoresizingMask:8
        cView's addSubview:titleLabel
        
        set subLabel to current application's NSTextField's labelWithString:(my loc("Build OpenCore & Kexts"))
        subLabel's setFont:(current application's NSFont's systemFontOfSize:11)
        subLabel's setTextColor:(current application's NSColor's secondaryLabelColor())
        subLabel's setFrame:{{66, winH - topBar - 42}, {sideW - 80, 16}}
        subLabel's setAutoresizingMask:8
        cView's addSubview:subLabel
        
        -- Option rows: colored SF Symbol tile + title
        set optionSymbols to {"info.circle", "hammer.fill", "arrow.triangle.2.circlepath", "arrow.down.circle", "cpu", "book.fill", "shippingbox.fill", "clock.arrow.circlepath", "xmark.circle"}
        set colorClass to current application's NSColor
        set optionColors to {colorClass's systemBlueColor(), colorClass's systemOrangeColor(), colorClass's systemGreenColor(), colorClass's systemTealColor(), colorClass's systemPurpleColor(), colorClass's systemBrownColor(), colorClass's systemIndigoColor(), colorClass's systemPinkColor(), colorClass's systemRedColor()}
        set rowFont to current application's NSFont's systemFontOfSize:13 weight:0.23 -- medium
        set optionButtons to {}
        set btnY to winH - topBar - 98
        repeat with i from 1 to count of optionList
            set opt to item i of optionList
            set b to current application's NSButton's alloc()'s initWithFrame:{{14, btnY}, {sideW - 36, 34}}
            b's setButtonType:7
            b's setBordered:false
            b's setImage:(my tileIcon(item i of optionSymbols, item i of optionColors, 24))
            b's setImagePosition:2 -- image left of title
            b's setAlignment:0
            b's setFont:rowFont
            b's setTitle:("   " & (my loc(item 2 of opt)))
            b's setTag:i
            b's setTarget:me
            b's setAction:"runOption:"
            b's setAutoresizingMask:8
            cView's addSubview:b
            set end of optionButtons to b
            -- small gap before OpenCore Package and before Quit
            if i is 6 or i is 8 then
                set btnY to btnY - 50
            else
                set btnY to btnY - 40
            end if
        end repeat
        
        -- Credits (bottom of sidebar)
        set creditLabel to current application's NSTextField's labelWithString:((my loc("Credit OpenCore Team")) & " " & (character id 183) & " " & (my loc("Credit Apple")))
        creditLabel's setFont:(current application's NSFont's systemFontOfSize:11)
        creditLabel's setTextColor:(current application's NSColor's secondaryLabelColor())
        creditLabel's setFrame:{{18, 18}, {sideW - 30, 16}}
        creditLabel's setAutoresizingMask:32
        cView's addSubview:creditLabel
        
        -- Log view
        set scrollView to current application's NSScrollView's alloc()'s initWithFrame:{{sideW, 56}, {winW - sideW - 16, winH - 72 - topBar}}
        scrollView's setHasVerticalScroller:true
        scrollView's setHasHorizontalScroller:false
        scrollView's setBorderType:2
        scrollView's setAutoresizingMask:18
        set cSize to (scrollView's contentSize()) as record
        set cw to width of cSize
        set ch to height of cSize
        set logView to current application's NSTextView's alloc()'s initWithFrame:{{0, 0}, {cw, ch}}
        logView's setMinSize:{0, ch}
        logView's setMaxSize:{1.0E+7, 1.0E+7}
        logView's setVerticallyResizable:true
        logView's setHorizontallyResizable:false
        logView's setAutoresizingMask:2
        logView's textContainer()'s setContainerSize:{cw, 1.0E+7}
        logView's textContainer()'s setWidthTracksTextView:true
        logView's setTextContainerInset:{6, 6}
        logView's setEditable:false
        logView's setSelectable:true
        logView's setRichText:false
        logView's setBackgroundColor:(current application's NSColor's colorWithCalibratedWhite:0.12 alpha:1.0)
        scrollView's setDocumentView:logView
        cView's addSubview:scrollView
        
        -- Confirmation panel (shown over the log for Build OpenCore / Build Kexts)
        set cardW to 480
        set cardH to 370
        set logX to sideW
        set logY to 56
        set logW to winW - sideW - 16
        set logH to winH - 72 - topBar
        set confirmCard to current application's NSBox's alloc()'s initWithFrame:{{logX + (logW - cardW) / 2, logY + (logH - cardH) / 2}, {cardW, cardH}}
        confirmCard's setBoxType:4 -- custom
        confirmCard's setTitlePosition:0 -- no title
        confirmCard's setCornerRadius:12
        confirmCard's setBorderWidth:1
        confirmCard's setBorderColor:(current application's NSColor's separatorColor())
        confirmCard's setFillColor:(current application's NSColor's windowBackgroundColor())
        confirmCard's setContentViewMargins:{0, 0}
        confirmCard's setAutoresizingMask:45 -- stays centered
        set cardView to confirmCard's contentView()
        
        set confirmIcon to current application's NSImageView's alloc()'s initWithFrame:{{24, cardH - 72}, {48, 48}}
        cardView's addSubview:confirmIcon
        
        set confirmTitle to current application's NSTextField's labelWithString:""
        confirmTitle's setFont:(current application's NSFont's boldSystemFontOfSize:17)
        confirmTitle's setFrame:{{88, cardH - 58}, {cardW - 112, 24}}
        cardView's addSubview:confirmTitle
        
        set confirmBody to current application's NSTextField's wrappingLabelWithString:""
        confirmBody's setFont:(current application's NSFont's systemFontOfSize:13)
        confirmBody's setFrame:{{24, 150}, {cardW - 48, cardH - 82 - 150}}
        cardView's addSubview:confirmBody
        
        set confirmPassLabel to current application's NSTextField's wrappingLabelWithString:(my loc("Administrator password (to install nasm, iasl and mtoc in /usr/local/bin):"))
        confirmPassLabel's setFont:(current application's NSFont's systemFontOfSize:12)
        confirmPassLabel's setFrame:{{24, 110}, {cardW - 48, 34}}
        cardView's addSubview:confirmPassLabel
        
        set confirmPassField to current application's NSSecureTextField's alloc()'s initWithFrame:{{24, 82}, {cardW - 48, 24}}
        cardView's addSubview:confirmPassField
        
        set confirmError to current application's NSTextField's labelWithString:""
        confirmError's setFont:(current application's NSFont's systemFontOfSize:12)
        confirmError's setFrame:{{24, 58}, {cardW - 48, 18}}
        cardView's addSubview:confirmError
        
        set cancelBtn to current application's NSButton's alloc()'s initWithFrame:{{cardW - 24 - 120 - 10 - 120, 16}, {120, 32}}
        cancelBtn's setButtonType:7
        cancelBtn's setBezelStyle:1
        cancelBtn's setTitle:(my loc("Cancel"))
        cancelBtn's setKeyEquivalent:(character id 27) -- Esc
        cancelBtn's setTarget:me
        cancelBtn's setAction:"confirmCancel:"
        cardView's addSubview:cancelBtn
        
        set confirmOKButton to current application's NSButton's alloc()'s initWithFrame:{{cardW - 24 - 120, 16}, {120, 32}}
        confirmOKButton's setButtonType:7
        confirmOKButton's setBezelStyle:1
        confirmOKButton's setTitle:(my loc("Build"))
        confirmOKButton's setKeyEquivalent:(character id 13) -- Return (default button)
        confirmOKButton's setTarget:me
        confirmOKButton's setAction:"confirmOK:"
        cardView's addSubview:confirmOKButton
        
        -- Drop zone for OpenCore Package (same place as the password field)
        set dropZone to current application's OCDropView's alloc()'s initWithFrame:{{24, 58}, {cardW - 48, 90}}
        dropZone's setDelegateScript:me
        dropZone's registerForDraggedTypes:{current application's NSPasteboardTypeFileURL}
        set dropBox to current application's NSBox's alloc()'s initWithFrame:{{0, 0}, {cardW - 48, 90}}
        dropBox's setBoxType:4
        dropBox's setTitlePosition:0
        dropBox's setCornerRadius:10
        dropBox's setBorderWidth:2
        dropBox's setBorderColor:(current application's NSColor's separatorColor())
        dropBox's setFillColor:(current application's NSColor's controlBackgroundColor())
        dropZone's addSubview:dropBox
        set dropIcon to current application's NSImageView's alloc()'s initWithFrame:{{18, 25}, {40, 40}}
        dropIcon's setImage:(my coloredSymbol("folder.badge.plus", current application's NSColor's systemBlueColor(), 26))
        dropZone's addSubview:dropIcon
        set dropLabel to current application's NSTextField's wrappingLabelWithString:""
        dropLabel's setFont:(current application's NSFont's systemFontOfSize:13)
        dropLabel's setFrame:{{70, 11}, {cardW - 48 - 86, 68}}
        dropZone's addSubview:dropLabel
        dropZone's setHidden:true
        cardView's addSubview:dropZone
        
        set chooseButton to current application's NSButton's alloc()'s initWithFrame:{{24, 16}, {130, 32}}
        chooseButton's setButtonType:7
        chooseButton's setBezelStyle:1
        chooseButton's setTitle:(my loc("Choose" & (character id 8230)))
        chooseButton's setTarget:me
        chooseButton's setAction:"chooseForPackage:"
        chooseButton's setHidden:true
        cardView's addSubview:chooseButton
        
        confirmCard's setHidden:true
        cView's addSubview:confirmCard
        
        -- Bottom bar: status text + indeterminate progress bar, Save Log, Clear, Stop
        set statusLabel to current application's NSTextField's labelWithString:(my loc("Ready"))
        statusLabel's setFrame:{{sideW, 28}, {winW - sideW - 430, 18}}
        statusLabel's setAutoresizingMask:34
        cView's addSubview:statusLabel
        
        set runSpinner to current application's NSProgressIndicator's alloc()'s initWithFrame:{{sideW, 12}, {winW - sideW - 430, 12}}
        runSpinner's setStyle:0 -- bar
        runSpinner's setControlSize:1 -- small (thin bar)
        runSpinner's setIndeterminate:true
        runSpinner's setDisplayedWhenStopped:false
        runSpinner's setAutoresizingMask:34
        cView's addSubview:runSpinner
        
        set saveButton to current application's NSButton's alloc()'s initWithFrame:{{winW - 16 - 120 - 8 - 120 - 8 - 140, 12}, {140, 32}}
        saveButton's setButtonType:7
        saveButton's setBezelStyle:1
        saveButton's setTitle:(" " & (my loc("Save Log")))
        saveButton's setImage:(my coloredSymbol("square.and.arrow.down", current application's NSColor's systemBlueColor(), 13))
        saveButton's setImagePosition:2
        saveButton's setTarget:me
        saveButton's setAction:"saveLog:"
        saveButton's setAutoresizingMask:33
        cView's addSubview:saveButton
        
        set clearButton to current application's NSButton's alloc()'s initWithFrame:{{winW - 16 - 120 - 8 - 120, 12}, {120, 32}}
        clearButton's setButtonType:7
        clearButton's setBezelStyle:1
        clearButton's setTitle:(" " & (my loc("Clear")))
        clearButton's setImage:(my coloredSymbol("trash", current application's NSColor's systemGrayColor(), 13))
        clearButton's setImagePosition:2
        clearButton's setTarget:me
        clearButton's setAction:"clearLog:"
        clearButton's setAutoresizingMask:33
        cView's addSubview:clearButton
        
        set stopButton to current application's NSButton's alloc()'s initWithFrame:{{winW - 16 - 120, 12}, {120, 32}}
        stopButton's setButtonType:7
        stopButton's setBezelStyle:1
        stopButton's setTitle:(" " & (my loc("Stop")))
        stopButton's setImage:(my coloredSymbol("stop.fill", current application's NSColor's systemRedColor(), 13))
        stopButton's setImagePosition:2
        stopButton's setTarget:me
        stopButton's setAction:"stopTask:"
        stopButton's setEnabled:false
        stopButton's setAutoresizingMask:33
        cView's addSubview:stopButton
        
        appendLog(locf("Welcome %@, choose an option on the left.", short user name of (system info)) & linefeed, true)
    end buildMainWindow
    
    -- SF Symbol image at a point size; colored on macOS 12+ (template image on macOS 11)
    on coloredSymbol(symName, symColor, pointSize)
        set img to current application's NSImage's imageWithSystemSymbolName:symName accessibilityDescription:(missing value)
        if img is missing value then set img to current application's NSImage's imageWithSystemSymbolName:"gearshape.fill" accessibilityDescription:(missing value)
        if img is missing value then return missing value
        set symConfig to current application's NSImageSymbolConfiguration's configurationWithPointSize:pointSize weight:0.3
        if (current application's NSImageSymbolConfiguration's respondsToSelector:"configurationWithPaletteColors:") as boolean then
            set colorConfig to current application's NSImageSymbolConfiguration's configurationWithPaletteColors:{symColor}
            set symConfig to symConfig's configurationByApplyingConfiguration:colorConfig
        end if
        set configured to img's imageWithSymbolConfiguration:symConfig
        if configured is not missing value then set img to configured
        return img
    end coloredSymbol
    
    -- Rounded colored square with a white SF Symbol, drawn at 2x for Retina
    on tileIcon(symName, tileColor, displaySize)
        set tileSize to displaySize * 2
        set tile to current application's NSImage's alloc()'s initWithSize:{tileSize, tileSize}
        tile's lockFocus()
        tileColor's setFill()
        set roundPath to current application's NSBezierPath's bezierPathWithRoundedRect:{{0, 0}, {tileSize, tileSize}} xRadius:(tileSize * 0.23) yRadius:(tileSize * 0.23)
        roundPath's |fill|()
        set sym to my coloredSymbol(symName, current application's NSColor's whiteColor(), tileSize * 0.54)
        if sym is not missing value then
            set symSize to (sym's |size|()) as record
            set sw to width of symSize
            set sh to height of symSize
            sym's drawInRect:{{(tileSize - sw) / 2, (tileSize - sh) / 2}, {sw, sh}} fromRect:{{0, 0}, {0, 0}} operation:2 fraction:1.0
        end if
        tile's unlockFocus()
        tile's setSize:{displaySize, displaySize}
        return tile
    end tileIcon
    
    on runOption:sender
        set idx to (sender's tag()) as integer
        set opt to item idx of optionList
        set optKey to item 1 of opt
        if optKey is "X" then
            mainWindow's orderOut:me
            return
        end if
        if taskBusy then return
        if optKey is "1" then
            showConfirm(idx, loc("This program allows you to build OpenCore."), "~/Github/OpenCorePkg", loc("Build"))
            return
        else if optKey is "4" then
            showConfirm(idx, loc("This program allows you to build kexts for OpenCore."), "~/Github/Build-Kexts", loc("Build Kexts"))
            return
        else if optKey is "3" then
            -- Update rebuilds OpenCore: ask the admin password only if nasm/iasl/mtoc are missing
            if not toolsInstalled() then
                showConfirm(idx, loc("This program allows you to update and rebuild OpenCore."), "~/Github/OpenCorePkg", loc("Update"))
                return
            end if
        else if optKey is "PKG" then
            -- OpenCore Package: drop the EFI folder in the panel
            showPackagePanel(idx)
            return
        end if
        startTask(optKey, loc(item 2 of opt), "")
    end runOption:
    
    -- Show the confirmation panel for option idx (no osascript dialogs)
    on showConfirm(idx, introText, outFolder, okTitle)
        set confirmIdx to idx
        set confirmMode to "build"
        dropZone's setHidden:true
        chooseButton's setHidden:true
        confirmOKButton's setEnabled:true
        set missingList to missingTools()
        set needsPassword to (count of missingList) > 0
        set opt to item idx of optionList
        confirmIcon's setImage:(my tileIcon(item idx of optionSymbols, item idx of optionColors, 48))
        confirmTitle's setStringValue:(loc(item 2 of opt))
        confirmBody's setStringValue:(introText & return & return & loc("You need Xcode and the Command Line Tools installed.") & return & loc("The output folder will be in") & " " & (character id 10148) & " " & outFolder & return & return & loc("Works from macOS Big Sur 11 to macOS Tahoe 26"))
        confirmPassLabel's setHidden:(not needsPassword)
        confirmPassField's setHidden:(not needsPassword)
        confirmPassField's setStringValue:""
        confirmError's setStringValue:""
        if needsPassword then
            -- show which tools are missing (e.g. "Missing: nasm")
            set savedDelims to AppleScript's text item delimiters
            set AppleScript's text item delimiters to ", "
            set missingText to missingList as text
            set AppleScript's text item delimiters to savedDelims
            confirmError's setTextColor:(current application's NSColor's systemOrangeColor())
            confirmError's setStringValue:(locf("Missing: %@", missingText))
        end if
        confirmOKButton's setTitle:okTitle
        setOptionsEnabled(false)
        confirmCard's setHidden:false
        if needsPassword then mainWindow's makeFirstResponder:confirmPassField
    end showConfirm
    
    on hideConfirm()
        confirmPassField's setStringValue:""
        confirmError's setStringValue:""
        confirmCard's setHidden:true
        setOptionsEnabled(true)
    end hideConfirm
    
    on confirmCancel:sender
        if (confirmCard's isHidden()) as boolean then return
        hideConfirm()
        appendLog(loc("User cancelled.") & linefeed, true)
    end confirmCancel:
    
    on confirmOK:sender
        if (confirmCard's isHidden()) as boolean then return
        if confirmMode is "pkg" then
            if packageEFIPath is "" then return
            hideConfirm()
            startTask("PKG", loc("OpenCore Package"), "")
            return
        end if
        set pw to ""
        if needsPassword then
            set pw to (confirmPassField's stringValue()) as text
            if pw is "" then
                showConfirmError(loc("Enter your administrator password."))
                return
            end if
            confirmError's setTextColor:(current application's NSColor's secondaryLabelColor())
            confirmError's setStringValue:(loc("Checking password" & (character id 8230)))
            confirmError's |display|()
            if not passwordIsValid(pw) then
                confirmPassField's setStringValue:""
                showConfirmError(loc("Incorrect password, or this user is not an administrator."))
                mainWindow's makeFirstResponder:confirmPassField
                return
            end if
        end if
        set opt to item confirmIdx of optionList
        hideConfirm()
        startTask(item 1 of opt, loc(item 2 of opt), pw)
    end confirmOK:
    
    on showConfirmError(msg)
        confirmError's setTextColor:(current application's NSColor's systemRedColor())
        confirmError's setStringValue:msg
    end showConfirmError
    
    -- Same check as the script: are the build tools already in /usr/local/bin?
    -- OpenCore Package panel: drop zone for the EFI folder + Choose button
    on showPackagePanel(idx)
        set confirmIdx to idx
        set confirmMode to "pkg"
        set needsPassword to false
        set packageEFIPath to ""
        set opt to item idx of optionList
        confirmIcon's setImage:(my tileIcon(item idx of optionSymbols, item idx of optionColors, 48))
        confirmTitle's setStringValue:(loc(item 2 of opt))
        confirmBody's setStringValue:(loc("Drop your EFI folder below, or click Choose. OpenCore-Package.pkg will be created on the Desktop."))
        confirmPassLabel's setHidden:true
        confirmPassField's setHidden:true
        confirmPassField's setStringValue:""
        confirmError's setStringValue:""
        dropLabel's setTextColor:(current application's NSColor's secondaryLabelColor())
        dropLabel's setStringValue:(loc("Drop your EFI folder here"))
        dropBox's setBorderColor:(current application's NSColor's separatorColor())
        dropZone's setHidden:false
        chooseButton's setHidden:false
        confirmOKButton's setTitle:(loc("Create"))
        confirmOKButton's setEnabled:false
        setOptionsEnabled(false)
        confirmCard's setHidden:false
    end showPackagePanel
    
    -- Called by the drop zone while a folder is dragged over it
    on setDropHighlight:flag
        if (flag as boolean) then
            dropBox's setBorderColor:(current application's NSColor's controlAccentColor())
        else if packageEFIPath is not "" then
            dropBox's setBorderColor:(current application's NSColor's systemGreenColor())
        else
            dropBox's setBorderColor:(current application's NSColor's separatorColor())
        end if
    end setDropHighlight:
    
    -- Called by the drop zone (and by Choose...) with the dropped path
    on efiDropped:droppedPath
        set efiPath to resolveEFIFolder(droppedPath as text)
        if efiPath is "" then
            set packageEFIPath to ""
            dropBox's setBorderColor:(current application's NSColor's systemRedColor())
            dropLabel's setTextColor:(current application's NSColor's systemRedColor())
            dropLabel's setStringValue:(locf("This is not an EFI folder: %@", droppedPath as text))
            confirmOKButton's setEnabled:false
        else
            set packageEFIPath to efiPath
            dropBox's setBorderColor:(current application's NSColor's systemGreenColor())
            dropLabel's setTextColor:(current application's NSColor's labelColor())
            dropLabel's setStringValue:efiPath
            confirmOKButton's setEnabled:true
        end if
    end efiDropped:
    
    on chooseForPackage:sender
        current application's NSApp's activateIgnoringOtherApps:true
        set openPanel to current application's NSOpenPanel's openPanel()
        openPanel's setCanChooseDirectories:true
        openPanel's setCanChooseFiles:false
        openPanel's setAllowsMultipleSelection:false
        openPanel's setCanCreateDirectories:false
        openPanel's setMessage:(loc("Choose your EFI folder. OpenCore-Package.pkg will be created on the Desktop."))
        openPanel's setPrompt:(loc("Choose"))
        if ((openPanel's runModal()) as integer) is not 1 then return
        my efiDropped:((openPanel's |URL|()'s |path|()) as text)
    end chooseForPackage:
    
    -- EFI folder (named EFI), or a folder that contains EFI; "" if neither
    on resolveEFIFolder(thePath)
        set fm to current application's NSFileManager's defaultManager()
        set isDir to false
        set pathString to current application's NSString's stringWithString:thePath
        set {fileFound, isDir} to fm's fileExistsAtPath:thePath isDirectory:(reference)
        if not (fileFound as boolean) or not (isDir as boolean) then return ""
        if ((pathString's lastPathComponent()'s uppercaseString()) as text) is "EFI" then return thePath
        set {fileFound, isDir} to fm's fileExistsAtPath:(thePath & "/EFI") isDirectory:(reference)
        if (fileFound as boolean) and (isDir as boolean) then return thePath & "/EFI"
        return ""
    end resolveEFIFolder
    
    on toolsInstalled()
        return (count of missingTools()) = 0
    end toolsInstalled
    
    -- Names of the build tools missing in /usr/local/bin
    on missingTools()
        set fm to current application's NSFileManager's defaultManager()
        set missingList to {}
        repeat with toolName in {"nasm", "ndisasm", "iasl", "mtoc"}
            if not ((fm's fileExistsAtPath:("/usr/local/bin/" & (contents of toolName))) as boolean) then set end of missingList to (contents of toolName)
        end repeat
        return missingList
    end missingTools
    
    -- Check the admin password with sudo (password sent on stdin, never on the command line)
    on passwordIsValid(pw)
        try
            set checkTask to current application's NSTask's alloc()'s init()
            checkTask's setLaunchPath:"/usr/bin/sudo"
            checkTask's setArguments:{"-S", "-k", "-p", "", "-v"}
            set inPipe to current application's NSPipe's pipe()
            checkTask's setStandardInput:inPipe
            checkTask's setStandardOutput:(current application's NSFileHandle's fileHandleWithNullDevice())
            checkTask's setStandardError:(current application's NSFileHandle's fileHandleWithNullDevice())
            checkTask's |launch|()
            set pwData to (current application's NSString's stringWithString:(pw & linefeed))'s dataUsingEncoding:4
            (inPipe's fileHandleForWriting())'s writeData:pwData
            (inPipe's fileHandleForWriting())'s closeFile()
            checkTask's waitUntilExit()
            return ((checkTask's terminationStatus()) as integer) = 0
        on error
            return false
        end try
    end passwordIsValid
    
    on setOptionsEnabled(flag)
        repeat with i from 1 to count of optionButtons
            if item 1 of item i of optionList is not "X" then
                ((item i of optionButtons)'s setEnabled:flag)
            end if
        end repeat
    end setOptionsEnabled
    
    on startTask(optKey, optTitle, pw)
        if optKey is "PKG" then
            -- OpenCore Package: build OpenCore-Package.pkg with the chosen EFI folder (on the Desktop)
            set taskArgs to {POSIX path of (path to resource "Package"), packageEFIPath}
        else
            set taskArgs to {POSIX path of (path to resource "OpenCore-Creator"), "--app", optKey}
            if pw is not "" then set end of taskArgs to "--pass-stdin"
        end if
        
        -- Environment: same tools as in Terminal (nasm/iasl/mtoc live in /usr/local/bin)
        set env to (current application's NSProcessInfo's processInfo()'s environment())'s mutableCopy()
        set oldPath to env's objectForKey:"PATH"
        if oldPath is missing value then
            set oldPath to "/usr/bin:/bin:/usr/sbin:/sbin"
        else
            set oldPath to oldPath as text
        end if
        env's setObject:("/usr/local/bin:/opt/homebrew/bin:" & oldPath) forKey:"PATH"
        env's setObject:"dumb" forKey:"TERM"
        env's setObject:"0" forKey:"GIT_TERMINAL_PROMPT"
        if (env's objectForKey:"LANG") is missing value then env's setObject:"en_US.UTF-8" forKey:"LANG"
        
        set theTask to current application's NSTask's alloc()'s init()
        theTask's setLaunchPath:"/bin/bash"
        theTask's setArguments:taskArgs
        theTask's setEnvironment:env
        set thePipe to current application's NSPipe's pipe()
        theTask's setStandardOutput:thePipe
        theTask's setStandardError:thePipe
        set inPipe to missing value
        if pw is not "" then
            set inPipe to current application's NSPipe's pipe()
            theTask's setStandardInput:inPipe
        else
            theTask's setStandardInput:(current application's NSFileHandle's fileHandleWithNullDevice())
        end if
        
        set readHandle to thePipe's fileHandleForReading()
        set nc to current application's NSNotificationCenter's defaultCenter()
        nc's addObserver:me selector:"gotOutput:" |name|:(current application's NSFileHandleReadCompletionNotification) object:readHandle
        nc's addObserver:me selector:"taskEnded:" |name|:(current application's NSTaskDidTerminateNotification) object:theTask
        set pendingData to current application's NSMutableData's |data|()
        
        set currentTask to theTask
        set currentTitle to optTitle
        set stopRequested to false
        appendLog(linefeed & (character id 9654) & " " & optTitle & "   (" & ((current date) as text) & ")" & linefeed, true)
        setRunning(true, locf("Running: %@" & (character id 8230), optTitle))
        try
            theTask's |launch|()
            readHandle's readInBackgroundAndNotify()
            if inPipe is not missing value then
                -- the script reads the password once into a shell variable (not exported, not on disk)
                set pwData to (current application's NSString's stringWithString:(pw & linefeed))'s dataUsingEncoding:4
                (inPipe's fileHandleForWriting())'s writeData:pwData
                (inPipe's fileHandleForWriting())'s closeFile()
            end if
        on error errMsg
            nc's removeObserver:me
            set currentTask to missing value
            appendLog(locf("Cannot start the script: %@", errMsg) & linefeed, true)
            setRunning(false, loc("Error"))
        end try
    end startTask
    
    on gotOutput:aNotification
        set fh to aNotification's object()
        set theData to (aNotification's userInfo()'s objectForKey:(current application's NSFileHandleNotificationDataItem))
        if (theData's |length|()) as integer > 0 then
            handleChunk(theData)
            fh's readInBackgroundAndNotify()
        else
            -- End of output
            flushPending()
            current application's NSNotificationCenter's defaultCenter()'s removeObserver:me |name|:(current application's NSFileHandleReadCompletionNotification) object:fh
        end if
    end gotOutput:
    
    on handleChunk(theData)
        pendingData's appendData:theData
        set n to (pendingData's |length|()) as integer
        -- A chunk can end in the middle of a UTF-8 character (emoji): keep the last bytes for the next chunk
        repeat with trimLen from 0 to 3
            if n - trimLen <= 0 then return
            set headData to (pendingData's subdataWithRange:{location:0, |length|:(n - trimLen)})
            set s to (current application's NSString's alloc()'s initWithData:headData encoding:4)
            if s is not missing value then
                appendLog(s, false)
                if trimLen = 0 then
                    set pendingData to current application's NSMutableData's |data|()
                else
                    set pendingData to (pendingData's subdataWithRange:{location:(n - trimLen), |length|:trimLen})'s mutableCopy()
                end if
                return
            end if
        end repeat
        -- Not UTF-8: show it anyway
        flushPending()
    end handleChunk
    
    on flushPending()
        if pendingData is missing value then return
        if (pendingData's |length|()) as integer = 0 then return
        set s to (current application's NSString's alloc()'s initWithData:pendingData encoding:4)
        if s is missing value then set s to (current application's NSString's alloc()'s initWithData:pendingData encoding:30)
        set pendingData to current application's NSMutableData's |data|()
        if s is not missing value then appendLog(s, false)
    end flushPending
    
    on taskEnded:aNotification
        set theTask to aNotification's object()
        current application's NSNotificationCenter's defaultCenter()'s removeObserver:me |name|:(current application's NSTaskDidTerminateNotification) object:theTask
        set exitCode to (theTask's terminationStatus()) as integer
        -- small delay so the last output lines are shown before the final status
        my performSelector:"finishRun:" withObject:exitCode afterDelay:0.5
    end taskEnded:
    
    on finishRun:exitCode
        set codeValue to exitCode as integer
        if stopRequested then
            set msg to loc("Stopped")
        else if codeValue = 0 then
            set msg to loc("Done")
        else
            set msg to locf("Finished with errors (exit code %@)", codeValue as text)
        end if
        appendLog(linefeed & (character id 9632) & " " & currentTitle & ": " & msg & linefeed, true)
        set currentTask to missing value
        setRunning(false, currentTitle & ": " & msg)
    end finishRun:
    
    on setRunning(flag, statusText)
        set taskBusy to flag
        setOptionsEnabled(not flag)
        stopButton's setEnabled:flag
        if flag then
            runSpinner's startAnimation:me
        else
            runSpinner's stopAnimation:me
        end if
        statusLabel's setStringValue:statusText
    end setRunning
    
    on stopTask:sender
        if currentTask is missing value then return
        if not ((currentTask's isRunning()) as boolean) then return
        set stopRequested to true
        set thePid to (currentTask's processIdentifier()) as integer
        appendLog(linefeed & loc("Stopping" & (character id 8230)) & linefeed, true)
        -- stop the script and every process it started (git, xcodebuild, ...)
        try
            do shell script "kt(){ for c in $(/usr/bin/pgrep -P \"$1\"); do kt \"$c\"; done; kill -TERM \"$1\" 2>/dev/null; }; kt " & thePid & "; exit 0"
        end try
    end stopTask:
    
    -- Save the log to a .log file (default: Desktop, dated name)
    on saveLog:sender
        set logText to logView's |string|()
        if (logText's |length|()) as integer = 0 then
            statusLabel's setStringValue:(loc("The log is empty."))
            return
        end if
        set stamp to do shell script "date +%Y-%m-%d_%H-%M-%S"
        set savePanel to current application's NSSavePanel's savePanel()
        savePanel's setTitle:(loc("Save Log"))
        savePanel's setNameFieldStringValue:("OpenCore-Creator_" & stamp & ".log")
        savePanel's setDirectoryURL:(current application's NSURL's fileURLWithPath:(POSIX path of (path to desktop folder)))
        savePanel's setCanCreateDirectories:true
        current application's NSApp's activateIgnoringOtherApps:true
        if ((savePanel's runModal()) as integer) is not 1 then return
        set saveURL to savePanel's |URL|()
        set {didSave, saveError} to logText's writeToURL:saveURL atomically:true encoding:4 |error|:(reference)
        if didSave as boolean then
            set savedPath to (saveURL's |path|()) as text
            appendLog(linefeed & locf("Log saved: %@", savedPath) & linefeed, true)
            statusLabel's setStringValue:(loc("Log saved"))
        else
            appendLog(linefeed & locf("Cannot save the log: %@", (saveError's localizedDescription()) as text) & linefeed, true)
        end if
    end saveLog:
    
    on clearLog:sender
        logView's setString:""
    end clearLog:
    
    on appendLog(theText, isInfo)
        set cleanText to current application's NSString's stringWithString:theText
        -- remove any terminal escape codes
        set cleanText to cleanText's stringByReplacingOccurrencesOfString:"\\e\\[[0-9;?]*[A-Za-z]" withString:"" options:1024 range:{location:0, |length|:(cleanText's |length|())}
        if isInfo then
            set attrs to infoAttrs
        else
            set attrs to logAttrs
        end if
        set attrStr to current application's NSAttributedString's alloc()'s initWithString:cleanText attributes:attrs
        logView's textStorage()'s appendAttributedString:attrStr
        logView's scrollRangeToVisible:{location:(logView's textStorage()'s |length|()), |length|:0}
    end appendLog
    
    -- Localized text (Localizable.strings in each .lproj; the English text is the key)
    on loc(theKey)
        return (current application's NSBundle's mainBundle()'s localizedStringForKey:theKey value:theKey table:(missing value)) as text
    end loc
    
    on locf(theKey, theArg)
        set theText to current application's NSString's stringWithString:(loc(theKey))
        return (theText's stringByReplacingOccurrencesOfString:"%@" withString:(theArg as text)) as text
    end locf
    
    on awakeFromNib()
        set bundle to NSBundle's mainBundle()
        set AppletIcon to NSImage's alloc's initWithContentsOfFile:(bundle's pathForResource:"Applet" ofType:"png")
        set AssistantIcon to NSImage's alloc's initWithContentsOfFile:(bundle's pathForResource:"Assistant" ofType:"png")
        set statusItem to NSStatusBar's systemStatusBar's statusItemWithLength:-1 --
        statusItem's setImage:AppletIcon
        statusItem's setAlternateImage:AssistantIcon
        try
            (myMenu's itemWithTitle:"Quit")'s setTitle:(my loc("Quit"))
        end try
        statusItem's setMenu:myMenu
        statusItem's setToolTip:"StatusMenu"
        statusItem's setHighlightMode:true
    end awakeFromNib
    
    on applicationWillFinishLaunching:aNotification
        
    end applicationWillFinishLaunching:
    
    on applicationShouldTerminate:sender
        return current application's NSTerminateNow
    end applicationShouldTerminate:
    
end script
