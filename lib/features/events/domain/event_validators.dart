const minEventTextLength = 2;
const maxOpponentLength = 40;
const maxVenueNameLength = 40;
const minAddressLength = 5;
const maxAddressLength = 120;

bool isValidOpponent(String opponent) =>
    _hasLength(opponent, minEventTextLength, maxOpponentLength);

bool isValidVenueName(String name) =>
    _hasLength(name, minEventTextLength, maxVenueNameLength);

bool isValidAddress(String address) =>
    _hasLength(address, minAddressLength, maxAddressLength);

bool _hasLength(String value, int min, int max) {
  final length = value.trim().length;
  return length >= min && length <= max;
}
