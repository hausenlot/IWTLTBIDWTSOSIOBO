Okay things that I learned first

1. These are classes that I can actually import `ISUI/ISInventoryPane` it's under `C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\media\lua\client`. I am not sure if its like an import or we are replacing it but logically we are using it because we are using it's methods.
2. `Events` are the exposed event hook. Hmm like for example a doorbell. The button or the doorbell itself is the Event.InsertEvent that is built in on the game engine itself, then the action of pressing the button is equivalent to the game calling that Event. The noise you heard is the function we added.
```lua
    local function someFunc()
        print("Hello World or someting")
    end

    Events.OnInitGlobalModData.Add(someFunc) --The someFunc function is now added on OnInitGlobalModData so once the OnInitGlobalModData is called by the game engine the someFunc will happen as well!
```

The code itself is very minimal

1. On Load it will set up the `WATCH_LIST_KEY` the point of that is to have a persistent list and unfortunately this is being saved across saves. So if you play MP and SP you will have the same `WATCH_LIST_KEY`. By default it has one item which is the `Base.SheetMetal`
2. Adding an item on the Context menu, This is self explanatory. It just add add / remove on the context menu(this is the menu you see when you right click an item)
3. Okay this one is fun part, I made a wrapper for `refreshContainer`. Base on my understanding, The game is building the list of item you will see on the game engine first. You will be able to access it via `self.itemslist` so once that is built the wrapped function will start doing the scan. if anything matches on the watch list it we will rebuild the `self.itemslist` and put it on the top. That makes the selected item on the top of the list / container
4. Now we just need render a thin visible rect that is being drawned on visible row only. So if the item is collapsable it will draw the parent row only.

This playlist help me alot: [SimKDT](https://www.youtube.com/playlist?list=PL91PT-Vd7Vhp_eBA8pE4hCXPcrxHWgr_E)

Notes:

1. First I noticed that Digital Watches has red and black and well I use ItemID to match those. Unfortunately I will not making a fix here.
2. ~~The storage is actually not persistent, But since 42.23 has mod storage I will use that.~~
3. ~~Selecting Multiple Items and opening the context menu shows a lot of entry for the Loot this which clutter the user's context menu, We need to minimize it~~
4. ~~Remove the Placeholder for Sheet metal~~
5. This doesn't work on Knox Inventory or even Viewpoint's Inventory(Haven't tested it on Viewpoint) No plans on adapting on both.