#!/usr/bin/env bash
source ../ducktrace.sh

dt_setup "demo" "DEBUG"

dt_info "This is an info message"
dt_debug "Debugging details"
dt_warning "Low disk space"
dt_error "Oops, an error occurred"
dt_success "Recovered successfully"
dt_duck_say "Quack quack!"
