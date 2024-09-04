// Load all the controllers within this directory and all subdirectories.
// Controller files must be named *_controller.js.

import { application } from "./application"

// Register each controller with Stimulus
import controllers from "./**/*_controller.js"
controllers.forEach((controller) => {
  application.register(controller.name, controller.module.default)
})

import { Dropdown, Modal, Popover, Toggle, Slideover, Alert } from "tailwindcss-stimulus-components"
application.register('dropdown', Dropdown)
// application.register('modal', Modal)
application.register('popover', Popover)
application.register('toggle', Toggle)
application.register('slideover', Slideover)
application.register('alert', Alert)

import Flatpickr from 'stimulus-flatpickr'
application.register('flatpickr', Flatpickr)
