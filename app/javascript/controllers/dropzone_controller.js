import { Controller } from "@hotwired/stimulus"
import { DirectUpload } from "@rails/activestorage"
import Dropzone from "dropzone"
import { 
  getMetaValue, 
  toArray, 
  findElement, 
  removeElement, 
  insertAfter 
} from "../helpers"

export default class extends Controller {
  static targets = ["input", "previewTemplate", "previews", "filename"];

  connect() {
    // Define preview template
    const previewTemplate = `
      <div class="dz-preview dz-file-preview">
        <div class="mt-4 flex items-center justify-between text-sm border-b border-gray-100 pb-3">
          <div class="flex items-center gap-2">
            <div class="dz-image">
              <img data-dz-thumbnail class="h-10 w-10 object-cover rounded" />
            </div>
            <span class="dz-filename" data-dz-name></span>
          </div>
          <button type="button" class="text-red-600 hover:text-red-900" data-action="click->dropzone#removeFile">
            Remove
          </button>
        </div>
        <div class="mt-2 h-1 w-full bg-gray-200 rounded">
          <div class="dz-upload h-full bg-indigo-600 rounded" data-dz-uploadprogress style="width: 0%"></div>
        </div>
      </div>
    `;

    this.dropzone = new Dropzone(this.element, {
      url: this.url,
      headers: this.headers,
      clickable: false,
      autoProcessQueue: false,
      previewTemplate: previewTemplate,
      previewsContainer: this.element.querySelector('.dropzone-previews'),
      thumbnailWidth: 40,
      thumbnailHeight: 40,
      createImageThumbnails: true,
      parallelUploads: 1
    });
    
    this.dropzone.on("addedfile", file => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = this.inputTarget.name
      input.value = file.name
      input.dataset.dropzoneFile = file.upload.uuid
      this.element.appendChild(input)

      const upload = new DirectUpload(file, this.url, this)
      upload.create((error, blob) => {
        if (error) {
          // Handle the error
          console.error('Direct upload failed:', error)
        } else {
          // Update the hidden input with the signed blob id
          input.value = blob.signed_id
          file.upload.progress = 100
          file.upload.total = 100
          file.status = Dropzone.SUCCESS
          this.dropzone.emit("success", file)
          this.dropzone.emit("complete", file)
        }
      })
    })

    this.dropzone.on("removedfile", file => {
      // Remove hidden input
      const input = this.element.querySelector(`input[data-dropzone-file="${file.upload.uuid}"]`)
      if (input) input.remove()

      // Abort upload if in progress
      if (file.controller && file.controller.xhr) {
        file.controller.xhr.abort()
      }
    })

    this.hideFileInput();
    this.bindEvents();
    Dropzone.autoDiscover = false;
  }

  open(e) {
    e.preventDefault()
    this.inputTarget.disabled = false;
    this.inputTarget.click()
    this.inputTarget.disabled = true;
  }

  handleFiles(event) {
    const files = event.target?.files || event
    if (files) {
      Array.from(files).forEach(file => {
        this.dropzone.addFile(file)
      })
    }
  }

  removeFile(event) {
    event.preventDefault();
    const preview = event.target.closest('.dz-preview');
    if (!preview) return;
    
    const file = this.dropzone.files.find(f => f.previewElement === preview);
    if (file) {
      this.dropzone.removeFile(file);
    }
  }

  // Private
  hideFileInput() {
    this.inputTarget.disabled = true;
    this.inputTarget.style.display = "none";
  }

  bindEvents() {
    this.dropzone.on("canceled", file => {
      if (file.controller && file.controller.xhr) {
        file.controller.xhr.abort()
      }
    })
  }

  get headers() {
    return { "X-CSRF-Token": getMetaValue("csrf-token") };
  }

  get url() {
    return this.inputTarget.getAttribute("data-direct-upload-url");
  }

  get maxFiles() {
    return this.data.get("maxFiles") || 5;
  }

  get maxFileSize() {
    return this.data.get("maxFileSize") || 256;
  }

  get acceptedFiles() {
    return this.data.get("acceptedFiles");
  }

  get addRemoveLinks() {
    return this.data.get("addRemoveLinks") || true;
  }

  // DirectUpload delegate methods
  directUploadWillCreateBlobWithXHR(xhr) {
    xhr.upload.addEventListener("progress", event => this.directUploadDidProgress(event))
  }

  directUploadDidProgress(event) {
    const progress = event.loaded / event.total * 100
    const progressBar = this.element.querySelector('.dz-upload')
    if (progressBar) {
      progressBar.style.width = `${progress}%`
    }
  }
}

class DirectUploadController {
  constructor(source, file) {
    this.directUpload = createDirectUpload(file, source.url, this);
    this.source = source;
    this.file = file;
  }

  start() {
    this.file.controller = this;
    this.hiddenInput = this.createHiddenInput();
    this.directUpload.create((error, attributes) => {
      if (error) {
        removeElement(this.hiddenInput);
        this.emitDropzoneError(error);
      } else {
        this.hiddenInput.value = attributes.signed_id;
        this.emitDropzoneSuccess();
      }
    });
  }

  createHiddenInput() {
    const input = document.createElement("input");
    input.type = "hidden";
    input.name = this.source.inputTarget.name;
    insertAfter(input, this.source.inputTarget);
    return input;
  }

  directUploadWillStoreFileWithXHR(xhr) {
    this.bindProgressEvent(xhr);
    this.emitDropzoneUploading();
  }

  bindProgressEvent(xhr) {
    this.xhr = xhr;
    this.xhr.upload.addEventListener("progress", event =>
      this.uploadRequestDidProgress(event)
    );
  }

  uploadRequestDidProgress(event) {
    const element = this.source.element;
    const progress = (event.loaded / event.total) * 100;
    findElement(
      this.file.previewTemplate,
      ".dz-upload"
    ).style.width = `${progress}%`;
  }

  emitDropzoneUploading() {
    this.file.status = Dropzone.UPLOADING;
    this.source.dropzone.emit("processing", this.file);
  }

  emitDropzoneError(error) {
    this.file.status = Dropzone.ERROR;
    this.source.dropzone.emit("error", this.file, error);
    this.source.dropzone.emit("complete", this.file);
  }

  emitDropzoneSuccess() {
    this.file.status = Dropzone.SUCCESS;
    this.source.dropzone.emit("success", this.file);
    this.source.dropzone.emit("complete", this.file);
  }
}

function createDirectUploadController(source, file) {
  return new DirectUploadController(source, file);
}

function createDirectUpload(file, url, controller) {
  return new DirectUpload(file, url, controller);
}

function createDropZone(controller) {
  return new Dropzone(controller.element, {
    url: controller.url,
    headers: controller.headers,
    maxFiles: controller.maxFiles,
    maxFilesize: controller.maxFileSize,
    acceptedFiles: controller.acceptedFiles,
    addRemoveLinks: controller.addRemoveLinks,
    autoQueue: false,
    clickable: false
  });
}
