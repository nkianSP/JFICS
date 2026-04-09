import { LightningElement, api, track } from 'lwc';
import { deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class FileUploadWithList extends LightningElement {
    @api recordId;
    @api label = 'Upload Files';
    @api acceptedFormats = '.zip';
    @api allowMultiple = false;

    @track files = [];
    @api uploadedFileIds = [];

    handleUploadFinished(event) {
        const uploadedFiles = event.detail.files;
        uploadedFiles.forEach(file => {
            this.files = [...this.files, {
                name: file.name,
                documentId: file.documentId,
                url: `/lightning/r/ContentDocument/${file.documentId}/view`
            }];
            this.uploadedFileIds = [...this.uploadedFileIds, file.documentId];
        });
    }

    async handleDelete(event) {
        const docId = event.target.dataset.id;
        
        try {
            // 1. Delete the record from Salesforce
            await deleteRecord(docId);
            
            // 2. Remove from local display list
            this.files = this.files.filter(file => file.documentId !== docId);
            
            // 3. Update Flow output list
            this.uploadedFileIds = this.uploadedFileIds.filter(id => id !== docId);

            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: 'File deleted',
                variant: 'success'
            }));
        } catch (error) {
            console.error('Error deleting file', error);
        }
    }

    get hasFiles() {
        return this.files.length > 0;
    }
}