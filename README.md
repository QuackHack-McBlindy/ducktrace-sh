# **ducktrace‑sh**

A duck‑themed logging library for bash scripts.  
Provides colourful console output, automatic file logging, log rotation, and error state tracking.  

**🦆 Works seamlessly with the `ducktrace` family:**  
  - [ducktrace‑tui](https://github.com/QuackHack-McBlindy/ducktrace-tui) (TUI for Viewing logs and service management)  
  - [ducktrace‑logger](https://github.com/QuackHack-McBlindy/ducktrace-logger) (Rust apps)  
  - [ducktrace‑sh](https://github.com/QuackHack-McBlindy/ducktrace-sh) (Bash scripts)  

  
  
## **Features**

- **📄 Logs written to `~/.config/duckTrace/` (configurable)**

- **🎨 Colourful, duck‑themed console output**

- **📁 Respects `DT_LOG_LEVEL`, `DT_LOG_PATH`, `DT_LOG_FILE` environment variables**

- **⏱️ Automatic elapsed time in debug messages**

- **🚨 Error state file for external monitoring**

- **🔄 Simple log rotation (>1MB moves to `.old`)**

  
<br>   
  
## **Installation**


#### **Source**

```bash
$ git clone https://github.com/QuackHack-McBlindy/ducktrace-sh.git
$ source ducktrace-sh/ducktrace.sh
```


## **Usage**

```bash
#!/usr/bin/env bash
source /path/to/ducktrace.sh

# Initialise (optional – reads DT_LOG_LEVEL, DT_LOG_PATH, DT_LOG_FILE)
dt_setup "my-script" "DEBUG"

dt_info "Starting up"
dt_debug "This is a debug message"
dt_warning "Low disk space"
dt_error "Something went wrong"
dt_success "All good now"

dt_duck_say "Hello, world!"

# Timed debug messages
sleep 1.5
dt_debug "After sleep"
```  
    

## **Environment Variables**


`$DT_LOG_LEVEL` – Minimum level to log (default: INFO)

`$DT_LOG_PATH` – directory for log files (default: ~/.config/duckTrace/)

`$DT_LOG_FILE` – filename inside that directory (default: script-name.log) 

  
  
<br><br>
  

## **License**

**MIT**
