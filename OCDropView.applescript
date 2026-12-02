--
--  OCDropView.applescript
--  OpenCore Creator
--
--  Drop zone for the EFI folder (OpenCore Package).
--  The dropped path is sent to the app delegate with efiDropped:
--

script OCDropView
    property parent : class "NSView"
    property delegateScript : missing value

    -- A file or folder is dragged over the zone
    on draggingEntered:sender
        if delegateScript is not missing value then delegateScript's setDropHighlight:true
        return 1 -- NSDragOperationCopy
    end draggingEntered:

    on draggingUpdated:sender
        return 1 -- NSDragOperationCopy
    end draggingUpdated:

    on draggingExited:sender
        if delegateScript is not missing value then delegateScript's setDropHighlight:false
    end draggingExited:

    on prepareForDragOperation:sender
        return true
    end prepareForDragOperation:

    -- The item is dropped: give its path to the app
    on performDragOperation:sender
        set pb to sender's draggingPasteboard()
        set theURLs to pb's readObjectsForClasses:{current application's |NSURL|} options:(missing value)
        if theURLs is missing value then return false
        if (theURLs's |count|()) as integer = 0 then return false
        set thePath to ((theURLs's objectAtIndex:0)'s |path|()) as text
        if delegateScript is not missing value then
            delegateScript's setDropHighlight:false
            delegateScript's efiDropped:thePath
        end if
        return true
    end performDragOperation:

end script
