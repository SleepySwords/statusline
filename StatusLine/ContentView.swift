import SwiftUI

struct ContentView: View {
    var body: some View {
        EmptyView()
    }
    
    init() {
        let vstack = VStack {
            Text("Handle completion differently")
        };
        let view = NSHostingView(rootView: vstack)
        view.frame = NSRect(x:0, y:0, width:90, height:22)
        
        let menuItem = NSMenuItem()
        menuItem.view = view
        
        let vstack2 = VStack {
            Text("hii2")
        };
        let view2 = NSHostingView(rootView: vstack2)
        view2.frame = NSRect(x:0, y:0, width:40, height:22)
        
        let menuItem2 = NSMenuItem()
        menuItem2.view = view2
        
        let menu = NSMenu()
        menu.addItem(menuItem)
        menu.addItem(menuItem2)
        
        // Adding content view to the status bar
         //
         let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
         statusItem.menu = menu
         
         // Adding the status bar icon
         //
         statusItem.button?.addSubview(view)
         statusItem.button?.frame = view.frame
        
        // Adding content view to the status bar
         //
         let statusItem2 = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
         statusItem2.menu = menu
         
         // Adding the status bar icon
         //
         statusItem2.button?.addSubview(view2)
         statusItem2.button?.frame = view2.frame
    }
}

#Preview {
    ContentView()
}
