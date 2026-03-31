$(function() {

  $("form.delete_shipment").submit(function(event) {
    event.preventDefault();
    event.stopPropagation();

    var ok = confirm("Are you sure you want to delete this shipment? This cannot be undone!");
    if (ok) {
      this.submit();
    }
  });

});

$(function() {

  $("form.delete_trucker").submit(function(event) {
    event.preventDefault();
    event.stopPropagation();

    var ok = confirm("Warning! This will delete all shipments assigned to this trucking company. Are you sure you would like to proceed?");
    if (ok) {
      this.submit();
    }
  });

});

console.log('test')
