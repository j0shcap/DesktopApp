import { app, BrowserWindow, shell } from "electron";
import path from "node:path";

const DASHBOARD_URL = "http://nixin:8082";

const WINDOW_CONFIG = {
  width: 1440,
  height: 900,
  minWidth: 900,
  minHeight: 600,
  backgroundColor: "#0b1120",
};

let mainWindow: BrowserWindow | null = null;

app.setName("Home");

// Prevent multiple application instances.
const hasLock = app.requestSingleInstanceLock();

if (!hasLock) {
  app.quit();
} else {
  app.on("second-instance", () => {
    if (mainWindow) {
      if (mainWindow.isMinimized()) {
        mainWindow.restore();
      }

      mainWindow.focus();
    }
  });

  function createWindow() {
    const win = new BrowserWindow({
      ...WINDOW_CONFIG,
      title: "Home",
      autoHideMenuBar: true,
      show: false,

      webPreferences: {
        contextIsolation: true,
        nodeIntegration: false,
        sandbox: true,
      },
    });

    mainWindow = win;

    // Open external links in the system browser.
    win.webContents.setWindowOpenHandler(({ url }) => {
      void shell.openExternal(url);
      return { action: "deny" };
    });

    // Keep navigation inside the dashboard.
    win.webContents.on("will-navigate", (event, url) => {
      if (new URL(url).origin !== new URL(DASHBOARD_URL).origin) {
        event.preventDefault();
        void shell.openExternal(url);
      }
    });

    // Display the window once its initial content is ready.
    win.once("ready-to-show", () => {
      win.show();
    });

    win.on("closed", () => {
      mainWindow = null;
    });

    win.loadURL(DASHBOARD_URL).catch((error) => {
      console.error("Failed to load dashboard:", error);
    });
  }

  app.whenReady().then(() => {
    createWindow();

    app.on("activate", () => {
      if (BrowserWindow.getAllWindows().length === 0) {
        createWindow();
      }
    });
  });

  app.on("window-all-closed", () => {
    if (process.platform !== "darwin") {
      app.quit();
    }
  });
}
