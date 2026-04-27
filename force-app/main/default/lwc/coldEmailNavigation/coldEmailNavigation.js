import { LightningElement,track, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getEmailIds from '@salesforce/apex/ColdEmailNavigationController.getColdEmails';
import sendColdEmail from '@salesforce/apex/ColdEmailNavigationController.sendColdEmail';

export default class ColdEmailNavigation extends LightningElement {
  @api recordId
  @track emailIds = [];
  @track title;
  currentIndex = 0;

  connectedCallback() {
    this.loadEmails();
  }

  get currentIndexToShow() {
    return this.currentIndex + 1;
  }

  get currentEmailId() {
    return this.emailIds[this.currentIndex];
  }

  get disablePrevious() {
    return this.currentIndex === 0;
  }

  get disableNext() {
    return this.currentIndex === this.emailIds.length - 1;
  }

  handlePrevious() {
    if (this.currentIndex > 0) {
      this.currentIndex -= 1;
    }
    this.getTitle();
  }

  handleNext() {
    if (this.currentIndex < this.emailIds.length - 1) {
      this.currentIndex += 1;
    }
    this.getTitle();
  }

  loadEmails() {
    getEmailIds({
      recordId:this.recordId
    })
      .then(result => {
        this.emailIds = result;
        if (this.emailIds.length === 0) {
          console.error('No Messages found.');
        }
        this.getTitle();
      })
      .catch(error => {
        console.error('Error fetching email IDs:', error);
      });
  }

  handleSendEmail() {
    const recordId = this.emailIds[this.currentIndex];
    sendColdEmail({ recordId }).then(result => {
      this.dispatchEvent(
          new ShowToastEvent({
            title: 'Successo',
            message: result,
            variant: 'success',
          })
        );
      })
      .catch(error => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: 'Erro',
            message: 'Erro ao enviar o e-mail: ' + error.body.message,
            variant: 'error',
          })
        );
      });
  }

  getTitle(){
    this.title = "Cold Message "+(this.currentIndex+1)+" de "+this.emailIds.length;
  }
}